# Savchenko Maksym - Homework Module 6: Backup Script

## Варіант A - Скрипт бекапу логів

---

## 📋 Опис

Цей скрипт створює архівовані копії файлів журналів (логів) з часовою міткою для забезпечення безпеки дані. Скрипт включає такі функції:

- **Валідація аргументів**: Перевіряє, чи передано правильно 2 аргументи та чи існують вказані каталоги
- **Захист від паралельного запуску**: Використовує lock-файл для запобігання одночасному запуску
- **Архівація з часовою міткою**: Створює архив з назвою у форматі `logs_backup_YYYY-MM-DD_HH-MM.tar.gz`
- **Перевірка результатів**: Виводить інформативні повідомлення про успіх/невдачу
- **Колірний вивід**: Використовує кольори для кращої читаємості лог-повідомлень

---

## 📄 Код скрипта

```bash
#!/bin/bash

# ============================================================================
# Backup Script - savchenko_homework_module6
# ============================================================================
# Purpose: Create a timestamped tar.gz archive of log files with protection
#          against parallel execution using lock files
# Author: Savchenko Maksym
# ============================================================================

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Lock file location
LOCK_FILE="/tmp/backup.lock"

# ============================================================================
# FUNCTION: Display usage information
# ============================================================================
usage() {
    echo "Usage: ./backup.sh <logs_directory> <backup_directory>"
    echo ""
    echo "Arguments:"
    echo "  logs_directory    - Path to the directory containing log files"
    echo "  backup_directory  - Path to the directory where backup will be stored"
    echo ""
    echo "Example:"
    echo "  ./backup.sh /var/log /backup/logs"
}

# ============================================================================
# STEP 1: Validate Arguments
# ============================================================================

# Check if exactly 2 arguments are provided
if [ $# -ne 2 ]; then
    echo -e "${RED}Error: Invalid number of arguments${NC}"
    usage
    exit 1
fi

LOGS_DIR="$1"
BACKUP_DIR="$2"

# Check if both arguments are existing directories
if [ ! -d "$LOGS_DIR" ]; then
    echo -e "${RED}Error: Logs directory does not exist: $LOGS_DIR${NC}"
    usage
    exit 1
fi

if [ ! -d "$BACKUP_DIR" ]; then
    echo -e "${RED}Error: Backup directory does not exist: $BACKUP_DIR${NC}"
    usage
    exit 1
fi

# ============================================================================
# STEP 2: Protect Against Parallel Execution
# ============================================================================

# Check if backup is already running (lock file exists)
if [ -f "$LOCK_FILE" ]; then
    echo -e "${YELLOW}Backup already running${NC}"
    exit 0
fi

# Create lock file
touch "$LOCK_FILE"

# Set trap to remove lock file on script exit
trap "rm -f $LOCK_FILE" EXIT

# ============================================================================
# STEP 3: Create Archive with Timestamp
# ============================================================================

# Generate timestamp in YYYY-MM-DD_HH-MM format
TIMESTAMP=$(date +"%Y-%m-%d_%H-%M")

# Create archive filename
ARCHIVE_NAME="logs_backup_${TIMESTAMP}.tar.gz"
ARCHIVE_PATH="${BACKUP_DIR}/${ARCHIVE_NAME}"

# Display backup process information
echo -e "${YELLOW}Starting backup process...${NC}"
echo "Logs directory:   $LOGS_DIR"
echo "Backup directory: $BACKUP_DIR"
echo "Archive name:     $ARCHIVE_NAME"
echo ""

# ============================================================================
# STEP 4: Execute Backup and Verify Result
# ============================================================================

# Create the tar.gz archive
# -C: Change to directory before archiving
# -z: Compress with gzip
# -f: Write to file
# -v: Verbose output (shows files being archived)
if tar -C "$(dirname "$LOGS_DIR")" -czf "$ARCHIVE_PATH" "$(basename "$LOGS_DIR")" 2>/dev/null; then
    # Backup succeeded - display success message
    echo -e "${GREEN}Backup created: $ARCHIVE_PATH${NC}"

    # Display archive information
    if [ -f "$ARCHIVE_PATH" ]; then
        FILE_SIZE=$(du -h "$ARCHIVE_PATH" | cut -f1)
        echo -e "${GREEN}Archive size: $FILE_SIZE${NC}"
    fi

    exit 0
else
    # Backup failed - display error message and exit with code 2
    echo -e "${RED}Backup failed${NC}"
    exit 2
fi
```

---

## 🧪 Тестування скрипта

### Тест 1: Виклик без аргументів

```bash
$ ./backup.sh
```

**Очікуваний результат:**

```
Error: Invalid number of arguments
Usage: ./backup.sh <logs_directory> <backup_directory>

Arguments:
  logs_directory    - Path to the directory containing log files
  backup_directory  - Path to the directory where backup will be stored

Example:
  ./backup.sh /var/log /backup/logs
```

**Код виходу:** `1` ✓

---

### Тест 2: Аргумент не є каталогом

```bash
$ ./backup.sh /nonexistent/path /backup
```

**Очікуваний результат:**

```
Error: Logs directory does not exist: /nonexistent/path
Usage: ./backup.sh <logs_directory> <backup_directory>
...
```

**Код виходу:** `1` ✓

---

### Тест 3: Успішна архівація

```bash
$ ./backup.sh /var/log /backup/logs
```

**Очікуваний результат:**

```
Starting backup process...
Logs directory:   /var/log
Backup directory: /backup/logs
Archive name:     logs_backup_2026-06-16_15-30.tar.gz

Backup created: /backup/logs/logs_backup_2026-06-16_15-30.tar.gz
Archive size: 2.5M
```

**Код виходу:** `0` ✓

---

### Тест 4: Захист від паралельного запуску

```bash
# Запустити скрипт у першому терміналі (та лишити його виконуватися)
$ ./backup.sh /var/log /backup/logs &

# У другому терміналі запустити той же скрипт
$ ./backup.sh /var/log /backup/logs
```

**Очікуваний результат:**

```
Backup already running
```

**Код виходу:** `0` ✓

---

## 💡 Ключові особливості реалізації

### 1. **Валідація аргументів**

- Перевіряє кількість аргументів: `[ $# -ne 2 ]`
- Перевіряє існування каталогів: `[ ! -d "$LOGS_DIR" ]`

### 2. **Захист від паралельного запуску**

- Використовує lock-файл `/tmp/backup.lock`
- `trap "rm -f $LOCK_FILE" EXIT` - автоматично видаляє lock при завершенні

### 3. **Часова мітка**

- Формат: `YYYY-MM-DD_HH-MM`
- Команда: `date +"%Y-%m-%d_%H-%M"`

### 4. **Архівація**

- Команда tar з опціями:
  - `-C`: Зміна директорії перед архівацією
  - `-z`: Compression з gzip
  - `-f`: Запис у файл
  - `2>/dev/null`: Приховування помилок stderr

### 5. **Обробка помилок**

- Код виходу `1`: Помилка валідації аргументів
- Код виходу `2`: Помилка архівації
- Код виходу `0`: Успіх

### 6. **Колірний вивід**

- Використання ANSI escape кодів для більшої читаємості
- Червоний: помилки, Жовтий: інформація, Зелений: успіх

---
