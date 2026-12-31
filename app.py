import os, sqlite3
from flask import Flask, request, redirect, render_template_string

app = Flask(__name__)

def db():
    con = sqlite3.connect(os.getenv("DB_PATH", "leave.db"))
    con.execute("CREATE TABLE IF NOT EXISTS leaves (name TEXT, day TEXT, reason TEXT)")
    return con

PAGE = """<h1>Leave Request Portal - New</h1><p>Version: {{v}}</p>
<form method="post">
<input name="name" placeholder="Name" required>
<input name="day" type="date" required>
<input name="reason" placeholder="Reason" required>
<button>Apply</button></form>
<ul>{% for r in rows %}<li>{{r[0]}} - {{r[1]}} - {{r[2]}}</li>{% endfor %}</ul>"""

@app.route("/", methods=["GET", "POST"])
def home():
    con = db()
    if request.method == "POST":
        f = request.form
        with con:
            con.execute("INSERT INTO leaves VALUES (?,?,?)", (f["name"], f["day"], f["reason"]))
        con.close()
        return redirect("/")
    rows = con.execute("SELECT * FROM leaves").fetchall()
    con.close()
    return render_template_string(PAGE, rows=rows, v=os.getenv("APP_VERSION", "dev"))

@app.route("/health")
def health():
    return {"status": "ok"}
