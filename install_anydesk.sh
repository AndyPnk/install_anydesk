#!/bin/bash
set -euo pipefail

########################################
# Перевірка запуску від root
########################################

if [ "$EUID" -ne 0 ]; then
    echo "Помилка: скрипт повинен запускатися від root."
    exit 1
fi

echo "===== AnyDesk Installer ====="

########################################
# Шляхи
########################################

KEYRING="/usr/share/keyrings/anydesk.gpg"
REPO_LIST="/etc/apt/sources.list.d/anydesk-stable.list"

########################################
# Повідомлення
########################################

success() {
    echo "AnyDesk успішно встановлено."
    exit 0
}

already() {
    echo "AnyDesk вже встановлено."
    exit 0
}

fail() {
    echo "Помилка: не вдалося встановити AnyDesk."
    exit 1
}

########################################
# Чи вже встановлено?
########################################

if dpkg -s anydesk >/dev/null 2>&1; then
    already
fi

echo "Встановлюю AnyDesk..."

########################################
# Залежності для додавання репозиторію
########################################

apt-get update -qq
apt-get install -y -qq curl gnupg ca-certificates apt-transport-https >/dev/null

########################################
# GPG-ключ репозиторію (сучасний signed-by метод,
# без застарілого apt-key)
########################################

curl -fsSL https://keys.anydesk.com/repos/DEB-GPG-KEY | gpg --dearmor -o "$KEYRING"

########################################
# Додавання репозиторію
########################################

echo "deb [signed-by=$KEYRING] http://deb.anydesk.com/ all main" > "$REPO_LIST"

########################################
# Встановлення
########################################

apt-get update -qq
apt-get install -y -qq anydesk

########################################
# Фінальна перевірка
########################################

if ! dpkg -s anydesk >/dev/null 2>&1; then
    fail
fi

if ! command -v anydesk >/dev/null 2>&1; then
    fail
fi

########################################
# Успіх
########################################

success

exit 0
