// ============================================================
//  CONFIGURACIÓN: URL base de la API (API Gateway + ruta de la Lambda)
//  Equivale a {{baseUrl}}{{route}} del archivo .http
// ============================================================
const API_URL = "https://bx0i0omxaa.execute-api.mx-central-1.amazonaws.com/server_function";
// Para pruebas locales: "http://localhost:3000"
// ============================================================

const $ = id => document.getElementById(id);
let pacientes = [];
let citas = [];
let editId = null;      // paciente en edición
let editCita = null;    // cita en edición
let horarios = [];      // horarios semanales en el editor

$("srv").textContent = API_URL;

// ---------- utilidades ----------
function toast(msg, err) {
  const t = $("toast");
  t.textContent = typeof msg === "string" ? msg : JSON.stringify(msg);
  t.className = "on" + (err ? " err" : "");
  clearTimeout(toast.t);
  toast.t = setTimeout(() => t.className = "", 4000);
}

async function api(path, opts) {
  let res;
  try {
    res = await fetch(API_URL.replace(/\/$/, "") + path, opts);
  } catch (e) {
    throw new Error("No se pudo conectar con " + API_URL +
      ". Revisa la URL y que la API tenga CORS habilitado para este sitio (métodos GET, POST, PUT, PATCH, DELETE y header Content-Type).");
  }
  const text = await res.text();
  if (!res.ok) throw new Error(text || ("Error " + res.status));
  try { return JSON.parse(text); } catch { return text; }
}

function odId() {
  const n = parseInt($("od").value, 10);
  if (!n || n < 1) { toast("Escribe un ID de odontólogo válido", true); return null; }
  try { localStorage.setItem("odId", String(n)); } catch (e) {}
  return n;
}

const body = (method, b) => ({ method, headers: { "Content-Type": "application/json" }, body: JSON.stringify(b) });
const post  = b => body("POST", b);
const put   = b => body("PUT", b);
const patch = b => body("PATCH", b);

// arma query string omitiendo valores vacíos
function qs(o) {
  const p = new URLSearchParams();
  Object.entries(o).forEach(([k, v]) => { if (v !== "" && v != null) p.append(k, v); });
  return "?" + p.toString();
}

function el(tag, text, cls) {
  const e = document.createElement(tag);
  if (text != null) e.textContent = text;
  if (cls) e.className = cls;
  return e;
}

const fechaD  = s => s ? String(s).slice(0, 10) : "";
const fechaDT = s => s ? String(s).replace(" ", "T").slice(0, 16) : "";
const reqInt  = (id, msg) => {
  const n = parseInt($(id).value, 10);
  if (!n || n < 1) { toast(msg, true); return null; }
  return n;
};

// Muestra datos arbitrarios (array de objetos, objeto con arrays, valor simple)
// acciones(fila, clave) puede devolver una lista de botones.
function mostrar(cont, data, acciones, clave) {
  if (clave === undefined) cont.replaceChildren();
  if (Array.isArray(data)) {
    if (!data.length) { cont.append(el("p", "Sin resultados.", "none")); return; }
    if (typeof data[0] !== "object" || data[0] === null) {
      const ul = el("ul"); data.forEach(v => ul.append(el("li", String(v)))); cont.append(ul); return;
    }
    const cols = [...new Set(data.flatMap(r => Object.keys(r)))];
    const panel = el("div", null, "panel");
    const t = el("table");
    const hr = el("tr");
    cols.forEach(c => hr.append(el("th", c)));
    const conAcc = acciones && data.some(r => (acciones(r, clave) || []).length);
    if (conAcc) hr.append(el("th", ""));
    t.append(el("thead")); t.tHead.append(hr);
    const tb = el("tbody");
    data.forEach(r => {
      const tr = el("tr");
      cols.forEach(c => {
        const v = r[c];
        tr.append(el("td", v == null ? "" : (typeof v === "object" ? JSON.stringify(v) : String(v))));
      });
      if (conAcc) {
        const td = el("td", null, "act");
        (acciones(r, clave) || []).forEach(b => td.append(b));
        tr.append(td);
      }
      tb.append(tr);
    });
    t.append(tb); panel.append(t); cont.append(panel);
  } else if (data && typeof data === "object") {
    Object.entries(data).forEach(([k, v]) => {
      if (Array.isArray(v) || (v && typeof v === "object")) {
        cont.append(el("h3", k));
        mostrar(cont, v, acciones, k);
      } else {
        cont.append(el("p", k + ": " + (v == null ? "" : v)));
      }
    });
  } else {
    cont.append(el("pre", data == null || data === "" ? "(sin contenido)" : String(data)));
  }
}

function boton(txt, cls, fn) {
  const b = el("button", txt, "sm " + (cls || ""));
  b.onclick = fn;
  return b;
}

// ---------- pestañas ----------
$("tabs").addEventListener("click", ev => {
  const b = ev.target.closest("button"); if (!b) return;
  document.querySelectorAll("#tabs button").forEach(x => x.classList.toggle("on", x === b));
  ["pacientes", "citas", "agenda", "higiene"].forEach(t =>
    $("tab-" + t).classList.toggle("hide", t !== b.dataset.tab));
});

// ============================================================
//  PACIENTES
// ============================================================
async function cargar() {
  const od = odId(); if (od === null) return;
  try {
    pacientes = await api("/pacientes" + qs({ id_odontologo: od }));
    if (!Array.isArray(pacientes)) pacientes = [];
    pintar();
  } catch (e) {
    pacientes = [];
    pintar();
    toast(e.message, true);
  }
}

function pintar() {
  const q = $("q").value.trim().toLowerCase();
  const lista = pacientes.filter(p => p.nombre_completo.toLowerCase().includes(q));
  const tb = $("rows");
  tb.replaceChildren();
  lista.forEach(p => {
    const tr = el("tr");
    tr.append(el("td", p.id_paciente), el("td", p.nombre_completo));
    const td = el("td", null, "act");
    [["Ver", "ver", ""], ["Editar", "edit", ""], ["Eliminar", "del", "dng"]].forEach(([t, a, c]) => {
      const b = el("button", t, "sm " + c);
      b.dataset.a = a; b.dataset.id = p.id_paciente;
      td.append(b);
    });
    tr.append(td);
    tb.append(tr);
  });
  const em = $("empty");
  em.classList.toggle("hide", lista.length > 0);
  em.textContent = pacientes.length
    ? "Ningún paciente coincide con la búsqueda."
    : "Este odontólogo aún no tiene pacientes. Agrega el primero con “Nuevo paciente”.";
}

// GET /pacientes/detalle  (por id_paciente O por nombre, nunca ambos)
async function detalle(idOrNombre) {
  const od = odId(); if (od === null) return null;
  const f = { id_odontologo: od };
  if (typeof idOrNombre === "number") f.id_paciente = idOrNombre; else f.nombre = idOrNombre;
  const r = await api("/pacientes/detalle" + qs(f));
  return Array.isArray(r) ? (r[0] || null) : r;
}

async function ver(idOrNombre) {
  try {
    const d = await detalle(idOrNombre);
    if (!d) return toast("Paciente no encontrado", true);
    $("vTitle").textContent = d.paciente.nombre_completo;
    const b = $("vBody");
    b.replaceChildren();
    const dl = el("dl");
    [["Expediente", d.paciente.numero_expediente], ["Nacimiento", fechaD(d.paciente.fecha_nacimiento)], ["ID", d.paciente.id_paciente]]
      .forEach(([k, v]) => dl.append(el("dt", k), el("dd", v)));
    b.append(dl);

    b.append(el("h3", "Antecedentes patológicos"));
    if (d.antecedentes && d.antecedentes.length) {
      const ul = el("ul");
      d.antecedentes.forEach(a => ul.append(el("li", a.descripcion + (a.fecha_diagnostico ? " (" + fechaD(a.fecha_diagnostico) + ")" : ""))));
      b.append(ul);
    } else b.append(el("p", "Sin antecedentes registrados.", "none"));

    b.append(el("h3", "Consultas con este odontólogo"));
    if (d.consultas && d.consultas.length) {
      const ul = el("ul");
      d.consultas.forEach(c => ul.append(el("li", fechaD(c.fecha_consulta) + ": " + c.motivo_consulta)));
      b.append(ul);
    } else b.append(el("p", "Sin consultas.", "none"));

    $("dView").showModal();
  } catch (e) { toast(e.message, true); }
}

function abrirForm(modo, d) {
  editId = modo === "edit" ? d.paciente.id_paciente : null;
  $("form").reset();
  document.querySelectorAll(".only-new").forEach(n => n.classList.toggle("hide", modo === "edit"));
  $("exp").required = $("mot").required = modo === "new";
  $("fTitle").textContent = modo === "edit" ? "Editar paciente" : "Nuevo paciente";
  if (modo === "edit") {
    $("nom").value = d.paciente.nombre_completo;
    $("fn").value = fechaD(d.paciente.fecha_nacimiento);
  }
  $("dForm").showModal();
}

$("form").addEventListener("submit", async ev => {
  ev.preventDefault();
  const od = odId(); if (od === null) return;
  const btn = $("fOk"); btn.disabled = true;
  try {
    if (editId === null) {
      const desc = $("ad").value.trim();
      const id = await api("/pacientes", post({
        id_odontologo: od,
        numero_expediente: $("exp").value.trim(),
        nombre_completo: $("nom").value.trim(),
        fecha_nacimiento: $("fn").value,
        motivo_consulta: $("mot").value.trim(),
        antecedente: desc ? { descripcion: desc, fecha_diagnostico: $("af").value || null } : null
      }));
      toast("Paciente creado (ID " + id + ")");
    } else {
      const m = await api("/pacientes", put({
        id_paciente: editId,
        id_odontologo: od,
        nombre_completo: $("nom").value.trim(),
        fecha_nacimiento: $("fn").value
      }));
      toast(m);
    }
    $("dForm").close();
    cargar();
  } catch (e) { toast(e.message, true); }
  finally { btn.disabled = false; }
});

async function borrar(id) {
  const od = odId(); if (od === null) return;
  const p = pacientes.find(x => x.id_paciente === id);
  if (!confirm("¿Eliminar a " + (p ? p.nombre_completo : "este paciente") + "?\n\nSe borrarán tus consultas con él. El paciente solo se elimina por completo si ningún otro odontólogo lo atiende.")) return;
  try {
    const m = await api("/pacientes" + qs({ id_paciente: id, id_odontologo: od }), { method: "DELETE" });
    toast(m);
    cargar();
  } catch (e) { toast(e.message, true); }
}

$("rows").addEventListener("click", async ev => {
  const b = ev.target.closest("button"); if (!b) return;
  const id = parseInt(b.dataset.id, 10);
  if (b.dataset.a === "ver") ver(id);
  else if (b.dataset.a === "del") borrar(id);
  else if (b.dataset.a === "edit") {
    try { const d = await detalle(id); if (d) abrirForm("edit", d); else toast("Paciente no encontrado", true); }
    catch (e) { toast(e.message, true); }
  }
});
$("new").onclick = () => abrirForm("new");
$("reload").onclick = cargar;
$("q").oninput = pintar;
$("buscarSrv").onclick = () => {
  const n = $("q").value.trim();
  if (!n) return toast("Escribe un nombre en el buscador", true);
  ver(n);
};
$("od").onchange = () => { cargar(); citas = []; pintarCitas(); };
$("fCancel").onclick = () => $("dForm").close();
$("vClose").onclick = () => $("dView").close();

// ============================================================
//  CITAS
// ============================================================
const ESTADOS = ["programada", "confirmada", "completada", "cancelada", "no_asistio"];

async function cargarCitas() {
  const od = odId(); if (od === null) return;
  try {
    const r = await api("/citas" + qs({
      id_odontologo: od,
      desde: $("cDesde").value,
      hasta: $("cHasta").value,
      estado: $("cEstado").value,
      id_paciente: $("cPac").value
    }));
    citas = Array.isArray(r) ? r : [];
    pintarCitas(true);
  } catch (e) { citas = []; pintarCitas(true); toast(e.message, true); }
}

function pintarCitas(consultado) {
  const tb = $("cRows");
  tb.replaceChildren();
  citas.forEach(c => {
    const tr = el("tr");
    tr.append(
      el("td", c.id_cita),
      el("td", fechaDT(c.fecha_inicio).replace("T", " ")),
      el("td", c.duracion_min),
      el("td", c.nombre_completo ? c.nombre_completo + " (" + c.id_paciente + ")" : c.id_paciente),
      el("td", c.motivo)
    );
    const tdE = el("td");
    const sel = el("select");
    ESTADOS.forEach(s => { const o = el("option", s); o.value = s; sel.append(o); });
    sel.value = c.estado;
    sel.dataset.a = "estado"; sel.dataset.id = c.id_cita;
    tdE.append(sel);
    const td = el("td", null, "act");
    [["Editar", "edit", ""], ["Eliminar", "del", "dng"]].forEach(([t, a, k]) => {
      const b = el("button", t, "sm " + k);
      b.dataset.a = a; b.dataset.id = c.id_cita;
      td.append(b);
    });
    tr.append(tdE, td);
    tb.append(tr);
  });
  const em = $("cEmpty");
  em.classList.toggle("hide", citas.length > 0);
  em.textContent = consultado === true ? "No hay citas con esos filtros." : "Usa “Listar citas” para consultar.";
}

function abrirCita(c) {
  editCita = c ? c.id_cita : null;
  $("formCita").reset();
  document.querySelectorAll(".only-new-c").forEach(n => n.classList.toggle("hide", !!c));
  $("ctPac").required = !c;
  $("ctTitle").textContent = c ? "Editar cita" : "Nueva cita";
  if (c) {
    $("ctIni").value = fechaDT(c.fecha_inicio);
    $("ctDur").value = c.duracion_min;
    $("ctMot").value = c.motivo || "";
    $("ctNotas").value = c.notas || "";
  } else if ($("cPac").value) $("ctPac").value = $("cPac").value;
  $("dCita").showModal();
}

$("formCita").addEventListener("submit", async ev => {
  ev.preventDefault();
  const od = odId(); if (od === null) return;
  const btn = $("ctOk"); btn.disabled = true;
  try {
    const datos = {
      id_odontologo: od,
      fecha_inicio: $("ctIni").value,
      duracion_min: parseInt($("ctDur").value, 10),
      motivo: $("ctMot").value.trim(),
      notas: $("ctNotas").value.trim()
    };
    let m;
    if (editCita === null) {
      datos.id_paciente = parseInt($("ctPac").value, 10);
      if ($("ctForzar").checked) datos.forzar = true;
      m = await api("/citas", post(datos));
      toast(typeof m === "object" ? "Cita creada" : "Cita creada (ID " + m + ")");
    } else {
      datos.id_cita = editCita;
      m = await api("/citas", put(datos));
      toast(m);
    }
    $("dCita").close();
    cargarCitas();
  } catch (e) { toast(e.message, true); }
  finally { btn.disabled = false; }
});

$("cRows").addEventListener("change", async ev => {
  const s = ev.target.closest("select"); if (!s) return;
  const od = odId(); if (od === null) return;
  try {
    const m = await api("/citas", patch({ id_odontologo: od, id_cita: parseInt(s.dataset.id, 10), estado: s.value }));
    toast(m);
    cargarCitas();
  } catch (e) { toast(e.message, true); cargarCitas(); }
});

$("cRows").addEventListener("click", async ev => {
  const b = ev.target.closest("button"); if (!b) return;
  const id = parseInt(b.dataset.id, 10);
  const c = citas.find(x => x.id_cita === id);
  if (b.dataset.a === "edit") abrirCita(c);
  else if (b.dataset.a === "del") {
    const od = odId(); if (od === null) return;
    if (!confirm("¿Eliminar la cita " + id + "?")) return;
    try {
      const m = await api("/citas" + qs({ id_odontologo: od, id_cita: id }), { method: "DELETE" });
      toast(m); cargarCitas();
    } catch (e) { toast(e.message, true); }
  }
});

$("cListar").onclick = cargarCitas;
$("cNueva").onclick = () => abrirCita(null);
$("ctCancel").onclick = () => $("dCita").close();

// ============================================================
//  AGENDA
// ============================================================
function accionesAgenda(fila) {
  if (fila && fila.id_bloqueo != null) {
    return [boton("Eliminar bloqueo", "dng", () => eliminarBloqueo(fila.id_bloqueo))];
  }
  return [];
}

$("aConsultar").onclick = async () => {
  const od = odId(); if (od === null) return;
  if (!$("aDesde").value || !$("aHasta").value) return toast("Indica las fechas desde y hasta", true);
  try {
    const r = await api("/agenda" + qs({ id_odontologo: od, desde: $("aDesde").value, hasta: $("aHasta").value }));
    mostrar($("aOut"), r, accionesAgenda);
  } catch (e) { toast(e.message, true); }
};

$("dConsultar").onclick = async () => {
  const od = odId(); if (od === null) return;
  if (!$("dFecha").value) return toast("Indica la fecha", true);
  try {
    const r = await api("/agenda/disponibilidad" + qs({
      id_odontologo: od, fecha: $("dFecha").value,
      duracion_min: $("dDur").value, paso: $("dPaso").value
    }));
    mostrar($("dOut"), r);
  } catch (e) { toast(e.message, true); }
};

// --- horarios semanales ---
const DIAS = ["", "Lunes", "Martes", "Miércoles", "Jueves", "Viernes", "Sábado", "Domingo"];

function pintarHorarios() {
  const l = $("hList");
  l.replaceChildren();
  if (!horarios.length) l.append(el("p", "Sin horarios en el editor. Si guardas así, se eliminarán los horarios configurados.", "none"));
  horarios.forEach((h, i) => {
    const r = el("div", null, "hrow");
    const sel = el("select");
    for (let d = 1; d <= 7; d++) { const o = el("option", DIAS[d]); o.value = d; sel.append(o); }
    sel.value = h.dia_semana;
    sel.onchange = () => h.dia_semana = parseInt(sel.value, 10);
    const a = el("input"); a.type = "time"; a.value = h.hora_inicio; a.oninput = () => h.hora_inicio = a.value;
    const b = el("input"); b.type = "time"; b.value = h.hora_fin; b.oninput = () => h.hora_fin = b.value;
    r.append(sel, a, el("span", "a"), b, boton("Quitar", "dng", () => { horarios.splice(i, 1); pintarHorarios(); }));
    l.append(r);
  });
}

$("hAdd").onclick = () => { horarios.push({ dia_semana: 1, hora_inicio: "09:00", hora_fin: "18:00" }); pintarHorarios(); };
$("hPlantilla").onclick = () => {
  horarios = [1, 2, 3, 4, 5].map(d => ({ dia_semana: d, hora_inicio: "09:00", hora_fin: "18:00" }));
  pintarHorarios();
};
$("hGuardar").onclick = async () => {
  const od = odId(); if (od === null) return;
  if (horarios.some(h => !h.hora_inicio || !h.hora_fin)) return toast("Completa todas las horas", true);
  if (!confirm("Esto reemplaza todos los horarios semanales actuales. ¿Continuar?")) return;
  try {
    const m = await api("/agenda/horarios", put({ id_odontologo: od, horarios }));
    toast(m);
  } catch (e) { toast(e.message, true); }
};
pintarHorarios();

// --- bloqueos ---
$("bCrear").onclick = async () => {
  const od = odId(); if (od === null) return;
  if (!$("bIni").value || !$("bFin").value) return toast("Indica inicio y fin del bloqueo", true);
  try {
    const m = await api("/agenda/bloqueos", post({
      id_odontologo: od,
      fecha_inicio: $("bIni").value,
      fecha_fin: $("bFin").value,
      motivo: $("bMot").value.trim()
    }));
    toast(typeof m === "object" ? "Bloqueo creado" : "Bloqueo creado (ID " + m + ")");
  } catch (e) { toast(e.message, true); }
};

async function eliminarBloqueo(id) {
  const od = odId(); if (od === null) return;
  if (!confirm("¿Eliminar el bloqueo " + id + "?")) return;
  try {
    const m = await api("/agenda/bloqueos" + qs({ id_odontologo: od, id_bloqueo: id }), { method: "DELETE" });
    toast(m);
    if ($("aDesde").value && $("aHasta").value) $("aConsultar").click();
  } catch (e) { toast(e.message, true); }
}
$("bDel").onclick = () => {
  const id = reqInt("bId", "Escribe el ID del bloqueo");
  if (id !== null) eliminarBloqueo(id);
};

// ============================================================
//  HIGIENE ORAL (OHI-S)
// ============================================================
const PIEZAS = [16, 11, 26, 36, 31, 46];

function accionesHigiene(fila) {
  if (fila && fila.id_indice != null) {
    return [boton("Eliminar", "dng", () => eliminarHigiene(fila.id_indice))];
  }
  return [];
}

async function listarHigiene() {
  const od = odId(); if (od === null) return;
  const p = reqInt("hPac", "Escribe un ID de paciente válido"); if (p === null) return;
  try {
    const r = await api("/higiene" + qs({ id_odontologo: od, id_paciente: p }));
    mostrar($("hgOut"), r, accionesHigiene);
  } catch (e) { toast(e.message, true); }
}

async function eliminarHigiene(id) {
  const od = odId(); if (od === null) return;
  if (!confirm("¿Eliminar la evaluación OHI-S " + id + "?")) return;
  try {
    const m = await api("/higiene" + qs({ id_odontologo: od, id_indice: id }), { method: "DELETE" });
    toast(m);
    listarHigiene();
  } catch (e) { toast(e.message, true); }
}

function opcionesValor(sel) {
  const o0 = el("option", "—"); o0.value = ""; sel.append(o0);
  [0, 1, 2, 3].forEach(n => { const o = el("option", String(n)); o.value = n; sel.append(o); });
}

function abrirHigiene() {
  $("formHig").reset();
  $("hgPacF").value = $("hPac").value;
  $("hgFecha").value = new Date().toLocaleDateString("sv-SE"); // AAAA-MM-DD local
  const c = $("hgPiezas");
  c.replaceChildren();
  PIEZAS.forEach(p => {
    const r = el("div", null, "pz");
    const rs = el("select"); rs.id = "hr" + p; rs.title = "Residuos"; opcionesValor(rs);
    const ca = el("select"); ca.id = "hc" + p; ca.title = "Cálculo"; opcionesValor(ca);
    const lr = el("label", "Residuos"), lc = el("label", "Cálculo");
    const wr = el("div"), wc = el("div");
    wr.append(lr, rs); wc.append(lc, ca);
    r.append(el("span", "Pieza " + p), wr, wc);
    c.append(r);
  });
  $("dHig").showModal();
}

$("formHig").addEventListener("submit", async ev => {
  ev.preventDefault();
  const od = odId(); if (od === null) return;
  const piezas = [];
  for (const p of PIEZAS) {
    const r = $("hr" + p).value, c = $("hc" + p).value;
    if (r === "" && c === "") continue;
    if (r === "" || c === "") return toast("La pieza " + p + " necesita residuos y cálculo (o déjala vacía)", true);
    piezas.push({ pieza: p, residuos: parseInt(r, 10), calculo: parseInt(c, 10) });
  }
  if (piezas.length < 2) return toast("Se requieren al menos 2 piezas", true);
  const btn = $("hgOk"); btn.disabled = true;
  try {
    const m = await api("/higiene", post({
      id_odontologo: od,
      id_paciente: parseInt($("hgPacF").value, 10),
      fecha_evaluacion: $("hgFecha").value,
      observaciones: $("hgObs").value.trim(),
      piezas
    }));
    toast(typeof m === "object" ? "Evaluación creada" : "Evaluación creada: " + m);
    $("dHig").close();
    $("hPac").value = $("hgPacF").value;
    listarHigiene();
  } catch (e) { toast(e.message, true); }
  finally { btn.disabled = false; }
});

$("hgListar").onclick = listarHigiene;
$("hgNueva").onclick = abrirHigiene;
$("hgCancel").onclick = () => $("dHig").close();

// ---------- inicio ----------
try { const s = localStorage.getItem("odId"); if (s) $("od").value = s; } catch (e) {}
cargar();
