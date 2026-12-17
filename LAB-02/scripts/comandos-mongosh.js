// LAB-02 | Trazabilidad en MongoDB Community
// Estudiante: Arana Hernández Katherine | Grupo 4-3
// Servidor: MongoDB 7.0.50 Community en contenedor Docker (dba-u3-mongo)
//
// Registro de los comandos ejecutados, en orden. No está pensado para correrse
// completo de una vez: alterna la sesión del DBA con la de la aplicación.
// Las contraseñas de práctica se sustituyeron por <REDACTED>.

// ---------- 6.3 Usuarios y datos (primera conexión, sin credenciales) ----------
use admin
db.createUser({ user: "admin", pwd: "<REDACTED>", roles: ["root"] })
db.auth("admin", "<REDACTED>")
use comercial
db.createUser({ user: "app_ventas", pwd: "<REDACTED>", roles: [{ role: "readWrite", db: "comercial" }] })
db.clientes.insertMany([
  { _id: 1, nombre: "Ana López", correo: "ana.lopez@example.test", telefono: "6671234567", rfc: "LOAA850315ABC", edad: 41, ciudad: "Culiacán", codigo_postal: "80000" },
  { _id: 2, nombre: "Carlos Pérez", correo: "carlos.perez@example.test", telefono: "6672345678", rfc: "PECA900720DEF", edad: 35, ciudad: "Culiacán", codigo_postal: "80100" },
  { _id: 3, nombre: "María García", correo: "maria.garcia@example.test", telefono: "6673456789", rfc: "GAMA780912GHI", edad: 47, ciudad: "Mazatlán", codigo_postal: "82000" },
  { _id: 4, nombre: "Luis Torres", correo: "luis.torres@example.test", telefono: "6674567890", rfc: "TOLU920201JKL", edad: 34, ciudad: "Los Mochis", codigo_postal: "81200" },
  { _id: 5, nombre: "Laura Sánchez", correo: "laura.sanchez@example.test", telefono: "6675678901", rfc: "SALA880525MNO", edad: 38, ciudad: "Culiacán", codigo_postal: "80200" }
])

// ---------- 6.4 Función auxiliar (definir en cada sesión del DBA) ----------
function bitacora() { return db.adminCommand({ getLog: "global" }).log.map(l => JSON.parse(l)) }

// ---------- Actividad 1: edición y configuración ----------
db.version()
db.adminCommand({ buildInfo: 1 }).modules
db.serverCmdLineOpts().parsed

// ---------- Actividad 2: incidente sin perfilado ----------
db.clientes.find({}, { nombre: 1, rfc: 1, ciudad: 1 })
db.getProfilingStatus()
// Aplicación:
db.clientes.updateOne({ _id: 3 }, { $set: { rfc: "GAMA780912XXX" } })
// DBA:
db.system.profile.countDocuments()
bitacora().filter(e => JSON.stringify(e).includes("GAMA780912XXX")).length
bitacora().filter(e => JSON.stringify(e).includes("app-ventas-web")).map(e => ({ t: e.t, c: e.c, ctx: e.ctx, msg: e.msg }))

// ---------- Actividad 3: perfilador en nivel 2 ----------
db.setProfilingLevel(2)
db.getProfilingStatus()
// Aplicación:
db.clientes.find({ ciudad: "Culiacán" }, { nombre: 1, ciudad: 1 }).toArray()
db.clientes.updateOne({ _id: 3 }, { $set: { rfc: "GAMA780912XYZ" } })
db.clientes.deleteOne({ _id: 2 })
// DBA:
db.system.profile.find(
  { ns: "comercial.clientes" },
  { op: 1, ns: 1, command: 1, user: 1, client: 1, appName: 1, ts: 1, millis: 1, nreturned: 1, docsExamined: 1, nModified: 1, ndeleted: 1 }
).sort({ ts: 1 })
// Exportación previa al borrado -> system-profile-actividad-3.json
EJSON.stringify(db.system.profile.find({ ns: "comercial.clientes" }).sort({ ts: 1 }).toArray(), null, 2)

// ---------- Actividad 4: filtro ----------
db.setProfilingLevel(0)
db.system.profile.drop()
db.setProfilingLevel(1, { filter: { op: { $in: ["insert", "update", "remove"] } } })
db.getProfilingStatus()
// Aplicación:
db.clientes.find({ _id: 1 }).toArray()
db.clientes.updateOne({ _id: 1 }, { $set: { telefono: "6670000000" } })
// DBA:
db.system.profile.find({}, { op: 1, ns: 1, user: 1, appName: 1, "command.q": 1, "command.u": 1, ts: 1 })

// ---------- Actividad 5: accesos ----------
bitacora().filter(e => e.c === "ACCESS" && e.msg === "Failed to authenticate")
  .map(e => ({ t: e.t, id: e.id, ctx: e.ctx, user: e.attr.user, client: e.attr.client, error: e.attr.error, result: e.attr.result, app: e.attr.doc.application.name }))
bitacora().filter(e => e.msg === "Successfully authenticated" && e.attr.user === "app_ventas").slice(-1)
  .map(e => ({ t: e.t, id: e.id, ctx: e.ctx, client: e.attr.client, result: e.attr.result, app: e.attr.doc.application.name }))

// ---------- Actividad 6: correlación por ctx ----------
bitacora().filter(e => e.msg === "Profiler settings changed").map(e => ({ t: e.t, ctx: e.ctx, msg: e.msg, attr: e.attr }))
bitacora().filter(e => e.msg === "Successfully authenticated" && bitacora().filter(p => p.msg === "Profiler settings changed").map(p => p.ctx).includes(e.ctx))
  .map(e => ({ t: e.t, ctx: e.ctx, user: e.attr.user, db: e.attr.db, client: e.attr.client }))

// ---------- Actividad 7: instantáneas de privilegios (control compensatorio) ----------
// Se ejecutó antes y después del cambio de rol:
db.getSiblingDB("auditoria").instantaneas_privilegios.insertOne({
  momento: new Date(),
  tomada_por: db.runCommand({ connectionStatus: 1 }).authInfo.authenticatedUsers,
  usuarios: db.getUsers().users.map(u => ({ user: u.user, db: u.db, roles: u.roles }))
})
db.setProfilingLevel(2)
db.grantRolesToUser("app_ventas", [{ role: "dbAdmin", db: "comercial" }])
db.system.profile.countDocuments({ "command.grantRolesToUser": { $exists: true } })
bitacora().filter(e => JSON.stringify(e).includes("grantRoles")).length
db.getSiblingDB("auditoria").instantaneas_privilegios.find({}, { _id: 0 }).sort({ momento: 1 })
db.revokeRolesFromUser("app_ventas", [{ role: "dbAdmin", db: "comercial" }])
db.setProfilingLevel(1, { filter: { op: { $in: ["insert", "update", "remove"] } } })

// ---------- Actividad 8: exportación ----------
// -> system-profile.json
EJSON.stringify(db.system.profile.find({}, { op: 1, ns: 1, user: 1, client: 1, appName: 1, ts: 1, "command.q": 1, "command.u": 1 }).toArray(), null, 2)
// -> bitacora-mongod.log
db.adminCommand({ getLog: "global" }).log.join("\n")
// Antes y después de reiniciar el contenedor:
db.getProfilingStatus()
db.system.profile.countDocuments()
bitacora().length
