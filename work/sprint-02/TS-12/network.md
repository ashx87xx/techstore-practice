# S2-03. Сетевая защита

Вариант: 1.2

Компания: TechStore

Подразделение: Магазин №2

Код: TS-12

Файл проекта: [network.pkt](network.pkt)

## Топология

Маршрутизатор R1 (1941), коммутатор SW1 (2960), PC-CASH, PC-ADMIN и SRV

R1 Gi0/0 подключён к SW1 Gi0/1 через trunk

## Адресный план

| Устройство / интерфейс | IP-адрес | Маска | Шлюз | VLAN |
|---|---|---|---|---|
| PC-CASH | 10.12.10.10 | /24 | 10.12.10.1 | 10 |
| PC-ADMIN | 10.12.20.10 | /24 | 10.12.20.1 | 20 |
| SRV | 10.12.30.10 | /24 | 10.12.30.1 | 30 |
| R1 Gi0/0.10 | 10.12.10.1 | /24 | — | 10 |
| R1 Gi0/0.20 | 10.12.20.1 | /24 | — | 20 |
| R1 Gi0/0.30 | 10.12.30.1 | /24 | — | 30 |

## Настройка VLAN

| VLAN | Название | Порт SW1 |
|---|---|---|
| 10 | CASH | Fa0/1 |
| 20 | ADMIN | Fa0/3 |
| 30 | SERVER | Fa0/5 |

Порт Gi0/1 настроен в режиме trunk с разрешёнными VLAN 10, 20, 30

На R1 настроены подынтерфейсы с encapsulation dot1Q для маршрутизации между VLAN

На SRV включён HTTP

## Настройка ACL

CASH_ACL:

```text
ip access-list extended CASH_ACL
 permit tcp 10.12.10.0 0.0.0.255 host 10.12.30.10 eq 80
 permit icmp 10.12.10.0 0.0.0.255 host 10.12.10.1 echo
 deny ip 10.12.10.0 0.0.0.255 10.12.30.0 0.0.0.255
 deny ip 10.12.10.0 0.0.0.255 10.12.20.0 0.0.0.255
 permit ip 10.12.10.0 0.0.0.255 any
```

ADMIN_ACL:

```text
ip access-list extended ADMIN_ACL
 permit tcp 10.12.20.0 0.0.0.255 host 10.12.30.10 eq 80
 permit icmp 10.12.20.0 0.0.0.255 host 10.12.30.10 echo
 permit icmp 10.12.20.0 0.0.0.255 host 10.12.20.1 echo
 deny ip 10.12.20.0 0.0.0.255 10.12.30.0 0.0.0.255
 deny ip 10.12.20.0 0.0.0.255 10.12.10.0 0.0.0.255
 permit ip 10.12.20.0 0.0.0.255 any
```

Применение ACL:

```text
interface GigabitEthernet0/0.10
 ip access-group CASH_ACL in
interface GigabitEthernet0/0.20
 ip access-group ADMIN_ACL in
```

Трафик между VLAN проходит через R1 и проверяется входящими ACL. Кассиру разрешён HTTP к серверу, администратору разрешены HTTP и ping. Обращения между рабочими VLAN запрещены. Доступ к собственным шлюзам сохранён

## Матрица проверок

| Источник | Назначение | Проверка | До ACL | После ACL |
|---|---|---|---|---|
| PC-CASH | SRV | HTTP | Работает | Работает |
| PC-CASH | SRV | Ping | Работает | Запрещён |
| PC-ADMIN | SRV | HTTP | Работает | Работает |
| PC-ADMIN | SRV | Ping | Работает | Работает |
| PC-CASH | PC-ADMIN | Ping | Работает | Запрещён |
| PC-ADMIN | PC-CASH | Ping | Работает | Запрещён |
| PC-CASH | 10.12.10.1 | Ping | Работает | Работает |
| PC-ADMIN | 10.12.20.1 | Ping | Работает | Работает |

## Проверка конфигурации

Выполнены команды:

```text
show vlan brief
show interfaces trunk
show ip interface brief
show ip route
show access-lists
show ip interface GigabitEthernet0/0.10
show ip interface GigabitEthernet0/0.20
```

VLAN активны, trunk пропускает VLAN 10, 20, 30. Подынтерфейсы R1 находятся в состоянии up/up. Все три подсети присутствуют в таблице маршрутизации. Счётчики ACL подтверждают разрешение и блокировку трафика. ACL применены во входящем направлении

Фактический вывод команд и результаты проверок представлены на скриншотах в отчёте

Конфигурации R1 и SW1 сохранены в startup-config, проект сохранён в network.pkt
