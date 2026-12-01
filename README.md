# PostgreSQL в Docker (bind-mount каталога данных)

Все действия — через `make` в этом каталоге. Пути параметризуемы:
`DATA_DIR` (каталог на хосте, по умолчанию `/home/vasa/data`) мапится внутрь
контейнера в `PGDATA_IN` (по умолчанию `/data/pg`).

## 1. Запустить контейнер с volume `/home/vasa/data:/data/pg`

```sh
make up
```

Эквивалент одной командой:

```sh
mkdir -p /home/vasa/data
docker run -d --name postgres \
  -e POSTGRES_PASSWORD=postgres \
  -e PGDATA=/data/pg \
  -p 5432:5432 \
  -v /home/vasa/data:/data/pg \
  postgres:16
```

## 2. Убить контейнер, не трогая `/home/vasa/data`

```sh
make down        # = docker rm -f postgres
```

`docker rm -f` удаляет только контейнер; bind-mount на хосте остаётся.

## 3. Посмотреть содержимое каталога

```sh
make ls          # = ls -la /home/vasa/data
```

## 4. Перенести каталог и запустить с новым путём

```sh
make move NEW=/home/newpath/data
```

Цель — любую директорию вида `/home/{{newpath}}/data`. Цель ещё не должна
существовать: `mv` переименовывает каталог целиком, затем контейнер
перезапускается с `-v /home/newpath/data:/data/pg` и данные сохраняются.

Эквивалент вручную:

```sh
docker rm -f postgres
mkdir -p /home/newpath
mv /home/vasa/data /home/newpath/data
docker run -d --name postgres \
  -e POSTGRES_PASSWORD=postgres \
  -e PGDATA=/data/pg \
  -p 5432:5432 \
  -v /home/newpath/data:/data/pg \
  postgres:16
```

## Прочее

- `make logs`, `make ps` — журнал и статус контейнера.
- Переопределение параметров: `make up DATA_DIR=/srv/pg PORT=5433 PASSWORD=secret`.
- Проверка изнутри: `docker exec postgres psql -U postgres -c 'select 1'`.
