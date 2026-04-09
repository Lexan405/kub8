# Домашнее задание к занятию «Установка Kubernetes»

---

## Архитектура кластера

### Компоненты Control Plane (мастер-нода)

| Компонент | Назначение | Статус |
|-----------|-----------|--------|
| `kube-apiserver` | Главный интерфейс управления кластером. Принимает запросы от `kubectl` и других компонентов | Running |
| `etcd` | Хранит все данные о состоянии кластера: конфигурации, секреты, метаданные | Running **(локально на мастере)** |
| `kube-scheduler` | Определяет, на какой ноде запускать поды, учитывая ресурсы и требования | Running |
| `kube-controller-manager` | Управляет контроллерами (ReplicaSet, Deployment), обеспечивая соответствие текущего состояния желаемому | Running |

### Компоненты Worker Nodes (рабочие ноды)

| Компонент | Назначение | Статус |
|-----------|-----------|--------|
| `kubelet` | Агент на каждой ноде, который запускает и управляет подами по командам от мастера | Active на всех 4 нодах |
| `kube-proxy` | Обеспечивает сетевое взаимодействие между подами и внешним миром (через iptables/IPVS) | Running (DaemonSet) |
| `containerd` | Container Runtime Interface (CRI) — запускает контейнеры внутри подов | `containerd://1.7.24` |

### 🔷 Дополнительные компоненты

| Компонент | Назначение |
|-----------|-----------|
| **Flannel (CNI)** | Сетевой плагин, обеспечивает маршрутизацию между подами на разных нодах |
| **CoreDNS** | Внутренняя система доменных имён кластера для обращения к сервисам по имени |

---

## Конфигурация кластера

| Параметр | Значение |
|----------|----------|
| **Операционная система** | Ubuntu 20.04.6 LTS |
| **Версия Kubernetes** | v1.28.15 |
| **Container Runtime (CRI)** | containerd 1.7.24 |
| **Сетевой плагин (CNI)** | Flannel |
| **etcd** | запущен локально на master-ноде как static pod |
| **Инструмент установки** | kubeadm |
| **Облачный провайдер** | Yandex Cloud |
| **Топология** | 1 master + 4 workers (одно-мастерная схема) |

---

## Результаты

### Статус всех нод

![1](screnshot/1.png)

### Системные поды

![2](screnshot/2.png)

### Подтверждение etcd запущен локально на мастере

![3](screnshot/3.png)

---

## Манифесты и конфигурации

### Официальные манифесты и документация

| Компонент | Ссылка | Команда применения |
|-----------|--------|-------------------|
| **Kubernetes packages (v1.28)** | [pkgs.k8s.io/v1.28/deb](https://pkgs.k8s.io/core:/stable:/v1.28/deb/) | `apt-get install kubelet kubeadm kubectl` |
| **GPG-ключ репозитория** | [Release.key](https://pkgs.k8s.io/core:/stable:/v1.28/deb/Release.key) | `curl ... \| gpg --dearmor` |
| **Flannel CNI** | [kube-flannel.yml](https://github.com/flannel-io/flannel/releases/latest/download/kube-flannel.yml) | `kubectl apply -f <url>` |

### Ключевые команды инициализации

```bash
# Инициализация мастера (CIDR должен совпадать с CNI)
kubeadm init --pod-network-cidr=10.244.0.0/16

# Применение сетевого плагина
kubectl apply -f https://github.com/flannel-io/flannel/releases/latest/download/kube-flannel.yml

# Присоединение воркеров (команда генерируется на мастере)
kubeadm token create --print-join-command