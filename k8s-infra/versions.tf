terraform {
  required_version = ">= 1.0"

  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"  # ← Правильный источник!
      version = ">= 0.120.0"           # Рекомендуется последняя стабильная версия
    }
  }
}
