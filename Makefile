.PHONY: portainer-up portainer-down portainer-logs portainer-ps

portainer-up:
	cd docker/compose/portainer && docker compose up -d

portainer-down:
	cd docker/compose/portainer && docker compose down

portainer-ps:
	cd docker/compose/portainer && docker compose ps

portainer-logs:
	docker logs portainer --tail 100
