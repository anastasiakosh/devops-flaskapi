import os
import time
import logging
from flask import Flask, jsonify, request
from prometheus_client import Counter, Histogram, generate_latest, CONTENT_TYPE_LATEST

# Basic JSON logging
logging.basicConfig(
level=logging.INFO,
format='{"time": "%(asctime)s", "level": "%(levelname)s", "message": "%(message)s"}'
)
logger = logging.getLogger(__name__)

app = Flask(__name__)

# Prometheus metrics
REQUEST_COUNT = Counter(
'http_requests_total',
'Total HTTP requests',
['method', 'endpoint', 'http_status']
)
REQUEST_LATENCY = Histogram(
'http_request_duration_seconds',
'HTTP request latency',
['endpoint']
)

@app.before_request
def start_timer():
request.start_time = time.time()

@app.after_request
def log_request(response):
latency = time.time() - getattr(request, 'start_time', time.time())
endpoint = request.path
REQUEST_LATENCY.labels(endpoint=endpoint).observe(latency)
REQUEST_COUNT.labels(method=request.method, endpoint=endpoint, http_status=response.status_code).inc()

logger.info(
f"method={request.method} path={endpoint} status={response.status_code} latency={latency:.4f}s"
)
return response

@app.route('/')
def root():
return jsonify({
'app': os.getenv('APP_NAME', 'flask-api'),
'message': 'Hello from Flask API!',
})

@app.route('/healthz')
def healthz():
return jsonify({'status': 'ok'})

@app.route('/items/<int:item_id>')
def get_item(item_id: int):
return jsonify({'id': item_id, 'name': f'Item {item_id}'})

@app.route('/metrics')
def metrics():
return generate_latest(), 200, {'Content-Type': CONTENT_TYPE_LATEST}

if __name__ == '__main__':
# Dev server only. In Docker/K8s we use gunicorn.
app.run(host='0.0.0.0', port=int(os.getenv('PORT', '8000')))
