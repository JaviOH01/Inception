name = Inception
all:
	@mkdir -p /home/frorella/data/;
	@mkdir -p /home/frorella/data/mariadb;
	@mkdir -p /home/frorella/data/wordpress;
	@docker-compose -f ./srcs/docker-compose.yml --env-file /home/frorella/.env up -d

build:
	@printf "Building ${name} configuration...\\n"
	@if [ ! -d "/home/frorella/data/" ]; then \
		mkdir -p /home/frorella/data/; \
	fi
	@if [ ! -d "/home/frorella/data/mariadb" ]; then \
		mkdir -p /home/frorella/data/mariadb; \
	fi
	@if [ ! -d "/home/frorella/data/wordpress" ]; then \
		mkdir -p /home/frorella/data/wordpress; \
	fi
	@docker-compose -f ./srcs/docker-compose.yml --env-file /home/frorella/.env up -d --build

down:
	@printf "Stopping ${name}...\\n"
	@docker-compose -f ./srcs/docker-compose.yml --env-file /home/frorella/.env down

re: down
	@printf "Rebuilding ${name}...\\n"
	@docker-compose -f ./srcs/docker-compose.yml --env-file /home/frorella/.env up -d --build
	@if [ ! -d "/home/frorella/data/" ]; then \
		mkdir -p /home/frorella/data/; \
	fi
	@if [ ! -d "/home/frorella/data/mariadb" ]; then \
		mkdir -p /home/frorella/data/mariadb; \
	fi
	@if [ ! -d "/home/frorella/data/wordpress" ]; then \
		mkdir -p /home/frorella/data/wordpress; \
	fi
clean: down
	@printf "Cleaning ${name}...\\n"
	@docker system prune -a
	@sudo chmod -R 777 /home/frorella/data
	@sudo rm -rf /home/frorella/data/wordpress/*
	@sudo rm -rf /home/frorella/data/mariadb/*

fclean:
	@printf "Full cleaning ${name}...\\n"
	#@sudo chmod -R 777 /home/frorella/data
	@sudo rm -rf /home/frorella/data/mariadb/*
	@sudo rm -rf /home/frorella/data/wordpress/*
	@sudo rm -rf /home/frorella/data/*
	@sudo rm -rf /home/frorella/data
	@docker stop $$(docker ps -a -q)
	@docker system prune --all --force --volumes
	@docker network prune --force
	@docker volume prune --force
	@docker volume rm $$(docker volume ls -q)

.PHONY	: all build down re clean fclean