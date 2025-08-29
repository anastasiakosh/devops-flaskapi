APP_NAME ?= flask-api
IMAGE ?= $(DOCKER_USER)/$(APP_NAME)
TAG ?= $(shell git rev-parse --short HEAD)
K8S_NS ?= default
RELEASE ?= flask-api

.PHONY: help
help:
@echo "Targets: setup, venv, test, lint, build, run, push, kind, minikube, helm-install, helm-upgrade"

venv:
python3 -m venv .venv && . .venv/bin/activate && pip install -r app/requirements.txt -r app/requirements.txt

setup:
pip install -r app/requirements.txt

test:
pytest -q

lint:
flake8 app

build:
docker build -t $(IMAGE):$(TAG) -t $(IMAGE):latest .

run:
docker run --rm -p 8000:8000 -e APP_NAME=$(APP_NAME) $(IMAGE):latest

push:
docker push $(IMAGE):$(TAG) && docker push $(IMAGE):latest

minikube:
minikube start --driver=docker || true
minikube addons enable metrics-server || true
minikube addons enable ingress || true

helm-install:
helm upgrade --install $(RELEASE) charts/flask-api \
--namespace $(K8S_NS) --create-namespace \
--set image.repository=$(IMAGE) \
--set image.tag=$(TAG)

helm-upgrade:
helm upgrade $(RELEASE) charts/flask-api \
--namespace $(K8S_NS) \
--set image.repository=$(IMAGE) \
--set image.tag=$(TAG)
