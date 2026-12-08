db:
	docker compose up -d
	sleep 3
	docker exec -i v_gubenko_db psql -U postgres -v ON_ERROR_STOP=1 < v.gubenko.sql

dump:
	docker exec -t v_gubenko_db pg_dump -U postgres --no-owner --no-privileges --clean --if-exists --create -d v.gubenko > v.gubenko.sql

check:
	docker exec -i v_gubenko_db psql -U postgres -d v.gubenko -c "\dt"
