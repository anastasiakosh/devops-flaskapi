import json
from app import app

def test_healthz():
    client = app.test_clien()
    res = client.get('/healthz')
    assert res.status_code == 200
    data = json.loads(res.data)
    assert data['status'] == 'ok'
