# Docker

```bash
docker ps                       # containers rodando
docker ps -a                    # todos
docker images                   # imagens

docker compose up -d            # subir stack
docker compose down             # parar
docker compose logs -f app      # logs
docker compose exec app sh      # shell no container

docker build -t nome:tag .      # build imagem
docker run -p 3000:3000 nome    # rodar

docker system df                # uso de disco
docker system prune -f          # limpar cache
docker volume ls                # volumes
```
