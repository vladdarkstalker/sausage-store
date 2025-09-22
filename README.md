# Инструкция по наладке сервисов

## Backend

Install Java 16 and maven and run:
```
cd backend
mvn package
cd target
java -jar sausage-store-0.0.1-SNAPSHOT.jar
```

## Frontend

Install NodeJS and npm on your computer and run:
```
cd frontend
npm install
npm run build
npm install -g http-server
sudo http-server ./dist/frontend/ -p 80 --proxy http://localhost:8080
```

# В поисках исходного кода

1) Когда мы запускаем скрипт sh, то наша оболочка порождает новый процесс в дирректории /proc/PID/....

2) Именно там нам надо найти найти наш запущенный скрипт, после удаления исходного кода.

3) Чтобы узнать PID процесса воспользуемся ps aux | grep /opt/script.sh, но возможны и другие способы.

4) Узнав PID заглянем в дирректорию ls /proc/1151/fd/ -> тут находятся все файлы (ссылки), которые держит процесс.

5) В одном из файлов лежит исходный код, посмотрим sudo cat /proc/1151/fd/10 и получим:
    while true; do
    date >> /opt/my.log
    sleep 1
    done

6) Готово!