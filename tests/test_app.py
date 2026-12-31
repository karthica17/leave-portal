from app import app

def test_health():
    assert app.test_client().get("/health").status_code == 200

def test_apply_leave(tmp_path, monkeypatch):
    monkeypatch.setenv("DB_PATH", str(tmp_path / "t.db"))
    c = app.test_client()
    c.post("/", data={"name": "Ravi", "day": "2027-01-05", "reason": "Family"})
    assert b"Ravi" in c.get("/").data
