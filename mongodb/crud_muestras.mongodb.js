// crud_muestras.mongodb.js
// Ejecutar por bloques: seleccionar y usar "Run Selected Lines From Playground".

use('aldemar');

// ===== MODELO Y CARGA =====
db.muestras.drop();

const centros = ['Calbuco Sur', 'Centro Chiloé (Sector Huito)',
                 'Punta Pelluco, módulo 104', 'Reloncaví Estuario'];
const estados = ['BORRADOR', 'ENVIADA', 'OBSERVADA', 'VALIDADA'];
const operadores = [
  { username: 'op01', nombre: 'Operario Demo' },
  { username: 'op02', nombre: 'Operario Dos' }
];

const docs = [];
for (let n = 1; n <= 24; n++) {
  const doc = {
    _id: n,
    centro: { id: (n % 4) + 1, nombre: centros[n % 4] },   // embebido
    operador: operadores[n % 2],                           // embebido
    ubicacion: { tren: 'T' + ((n % 3) + 1), linea: 'L' + ((n % 5) + 1) },
    tramoCm: 30,
    fecha: new Date(Date.now() - n * 86400000),
    cantidad: 150 + ((n * 37) % 200),
    estado: estados[n % 4]
  };
  if (doc.estado === 'OBSERVADA') doc.comentario = 'Revisar conteo';
  docs.push(doc);
}
db.muestras.insertMany(docs);
db.muestras.createIndex({ 'centro.nombre': 1, fecha: -1 });

// ===== CREATE =====
db.muestras.insertOne({
  _id: 25,
  centro: { id: 1, nombre: 'Calbuco Sur' },
  operador: { username: 'op01', nombre: 'Operario Demo' },
  ubicacion: { tren: 'T1', linea: 'L1' },
  tramoCm: 30,
  fecha: new Date(),
  cantidad: 210,
  estado: 'BORRADOR'
});

// ===== READ =====
db.muestras.find({ 'centro.nombre': 'Calbuco Sur' }).sort({ fecha: -1 });

// Total y promedio por centro
db.muestras.aggregate([
  { $group: { _id: '$centro.nombre', total: { $sum: 1 }, promedio: { $avg: '$cantidad' } } },
  { $sort: { promedio: -1 } }
]);

// ===== UPDATE =====
db.muestras.updateOne({ _id: 25 }, { $set: { estado: 'ENVIADA', cantidad: 225 } });
db.muestras.findOne({ _id: 25 });

// ===== DELETE =====
db.muestras.deleteOne({ _id: 25 });
db.muestras.countDocuments();   // debe dar 24
