# PostgreSQL в Docker с bind-mount каталога данных.
#
#   make up                                      # запустить контейнер (данные в /home/vasa/data)
#   make down                                    # убить контейнер, каталог данных не трогая
#   make ls                                      # содержимое каталога данных
#   make move NEW=/home/newpath/data             # перенести каталог и перезапустить с новым путём
#   make up DATA_DIR=/home/other/data            # запуск с произвольным путём
#   make logs / make ps                          # журнал / статус

CONTAINER  ?= postgres
IMAGE      ?= postgres:16
DATA_DIR   ?= /home/vasa/data
PGDATA_IN  ?= /data/pg
PORT       ?= 5432
PASSWORD   ?= postgres

.PHONY: up down ls move logs ps

up:
	@mkdir -p $(DATA_DIR)
	@docker rm -f $(CONTAINER) >/dev/null 2>&1 || true
	docker run -d --name $(CONTAINER) \
		-e POSTGRES_PASSWORD=$(PASSWORD) \
		-e PGDATA=$(PGDATA_IN) \
		-p $(PORT):5432 \
		-v $(DATA_DIR):$(PGDATA_IN) \
		$(IMAGE)

# Удаляет контейнер вместе с его внутренним слоем; bind-mount ($(DATA_DIR))
# на хосте остаётся нетронутым.
down:
	docker rm -f $(CONTAINER)

ls:
	ls -la $(DATA_DIR)

# make move NEW=/home/newpath/data
move:
	@test -n "$(NEW)" || { echo "usage: make move NEW=/home/newpath/data"; exit 1; }
	@docker rm -f $(CONTAINER) >/dev/null 2>&1 || true
	@mkdir -p $$(dirname "$(NEW)")
	mv "$(DATA_DIR)" "$(NEW)"
	$(MAKE) up DATA_DIR="$(NEW)"

logs:
	docker logs --tail 50 $(CONTAINER)

ps:
	docker ps --filter name=$(CONTAINER)
