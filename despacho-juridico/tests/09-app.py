"""Prueba de la aplicación web con el cliente de pruebas de Flask (sin levantar servidor).
Usa DB_NAME (la copia de pruebas) porque registra datos."""
import os, re, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "app"))
os.environ.update(WEB_PASSWORD="pw-prueba", SECRET_KEY="x")
os.environ.setdefault("PGHOST", "localhost")  # DB_NAME y PG* vienen del entorno: usar la copia de pruebas
from app import app
import base64
c = app.test_client()
auth = {"Authorization": "Basic " + base64.b64encode(b"despacho:pw-prueba").decode()}
def get(u): r = c.get(u, headers=auth); print(r.status_code, u); return r
print(c.get("/").status_code, "sin credenciales (esperado 401)")
r = get("/"); assert b"Panel del despacho" in r.data
r = get("/asuntos?estado=activo&q=2026"); assert b"asunto(s)" in r.data
r = get("/asuntos/1"); assert b"Expediente" in r.data
get("/asuntos/99999")
r = get("/registro"); tok = re.search(rb'name="csrf" value="([^"]+)"', r.data).group(1).decode()
d = dict(csrf=tok, id_juzgado="3", num_expediente="9001/2026", materia="civil", tipo="Pago de pesos", monto="12345.50",
         cliente="Cliente Web Prueba", tipo_persona="fisica", identificador="WEBP900101HDFRRL09", rol_procesal="actor",
         telefono="5511112222", cedula=os.popen("psql -At -d $DB_NAME -c \"select cedula from abogado order by cedula limit 1\"").read().strip())
r = c.post("/registro", data=d, headers=auth, follow_redirects=True); print("registro:", r.status_code, b"Asunto registrado" in r.data)
d2 = dict(d, identificador="MALA"); r = c.post("/registro", data=d2, headers=auth); print("registro inválido:", b"No se registr" in r.data)
r = c.post("/registro", data={k: v for k, v in d.items() if k != "csrf"}, headers=auth); print("sin csrf:", r.status_code)

assert r.status_code == 400
print("App: todo como se esperaba")
