.PHONY: help init up down restart pull clean rebuild \
	logs logs-app logs-api logs-auth logs-alarm logs-doc logs-db \
	rebuild-app rebuild-api rebuild-auth rebuild-alarm rebuild-doc fix-perms

help:
	@echo "GestSIS Dev - Commandes disponibles:"
	@echo "  make init     - Initialiser le projet (clone + config)"
	@echo "  make up       - Démarrer tous les services"
	@echo "  make down     - Arrêter tous les services"
	@echo "  make restart  - Redémarrer tous les services"
	@echo "  make logs     - Afficher les logs de tous les services"
	@echo "  make pull     - Mettre à jour tous les sous-modules (git pull sur main)"
	@echo "  make clean    - Arrêter et supprimer volumes + dépendances"
	@echo "  make rebuild  - Rebuild tous les containers"
	@echo "  make fix-perms - Rendre à l'utilisateur courant les fichiers créés par root (dépôt + volumes pnpm-store et gradle-cache)"
	@echo ""
	@echo "Logs par service:"
	@echo "  make logs-app   - Logs de l'application Vue"
	@echo "  make logs-api   - Logs de l'API Laravel"
	@echo "  make logs-auth  - Logs de l'Auth Laravel"
	@echo "  make logs-alarm - Logs du service Alarm Django"
	@echo "  make logs-doc   - Logs de la documentation VitePress"
	@echo "  make logs-db    - Logs de MySQL"
	@echo ""
	@echo "Rebuild par service:"
	@echo "  make rebuild-app | rebuild-api | rebuild-auth | rebuild-alarm | rebuild-doc"

up:
	docker compose up

down:
	docker compose down

restart:
	docker compose restart

logs:
	docker compose logs -f

logs-app:
	docker compose logs -f app

logs-api:
	docker compose logs -f api

logs-auth:
	docker compose logs -f auth

logs-alarm:
	docker compose logs -f alarm

logs-db:
	docker compose logs -f db

logs-doc:
	docker compose logs -f doc

init:
	@./init.sh

pull:
	@echo "📦 Mise à jour des sous-modules..."
	@git submodule foreach 'git switch -q main && git pull --ff-only'
	@echo "✅ Tous les sous-modules sont à jour"

clean:
	@echo "⚠️  Arrêt des services et suppression des volumes et dépendances..."
	docker compose down -v
	@# Supprimé via un conteneur : ces dossiers sont créés par root dans les conteneurs
	docker run --rm -v "$(CURDIR)":/work -w /work alpine rm -rf \
		GestSIS_API/vendor GestSIS_API/node_modules \
		GestSIS_Auth/vendor \
		GestSIS_Alarm/.venv \
		GestSIS_APP/node_modules \
		GestSIS_Doc/node_modules \
		GestSIS_API/typst
	@echo "✅ Nettoyage terminé"

rebuild:
	docker compose up --build

rebuild-app:
	docker compose up --build app

rebuild-api:
	docker compose up --build api

rebuild-auth:
	docker compose up --build auth

rebuild-alarm:
	docker compose up --build alarm

rebuild-doc:
	docker compose up --build doc

# Rend à l'utilisateur courant les fichiers créés par d'anciens conteneurs root (sans sudo)
fix-perms:
	docker run --rm -v "$(CURDIR)":/work alpine chown -R $(shell id -u):$(shell id -g) /work
	docker run --rm -v pnpm-store:/pnpm-store alpine chown -R $(shell id -u):$(shell id -g) /pnpm-store
	docker volume inspect gradle-cache >/dev/null 2>&1 && docker run --rm -v gradle-cache:/gradle alpine chown -R $(shell id -u):$(shell id -g) /gradle || true
