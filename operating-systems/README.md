# Операційні системи (`operational-systems`)

**Студент:** Сергій Цимбалюк-Морозов  
**Група:** 42-іпз  

Репозиторій містить виконані лабораторні роботи з курсу «Операційні системи».

## Перелік лабораторних робіт

- [Лабораторна робота №1. Робота з командним рядком, файловою системою та конвеєрами Bash](lab-01/)
- [Лабораторна робота №2. Системні виклики для роботи з файлами (`open`, `read`, `write`, `lseek`, `close`)](lab-02/)
- [Лабораторна робота №3. Керування процесами в POSIX (`fork`, `exec`, `waitpid`)](lab-03/)
- [Лабораторна робота №4. Потоки POSIX (`pthread`) та паралельне опрацювання даних](lab-04/)
- [Лабораторна робота №5. Алгоритми планування процесів (`FCFS`, `SJF`, `Round-Robin`)](lab-05/)
- [Лабораторна робота №6. Синхронізація потоків: стан гонитви, м'ютекси та семафори](lab-06/)

## Структура репозиторію

```text
operational-systems/
├── README.md
├── lab-01/
│   ├── data/
│   │   ├── readings.txt
│   │   └── measurements.txt
│   ├── backup/
│   │   └── readings-renamed.txt
│   ├── reports/
│   │   └── report.txt
│   └── setup.sh
├── lab-02/
│   ├── fd_demo.c
│   ├── copy_file.c
│   ├── notes.txt
│   └── notes-copy.txt
├── lab-03/
│   ├── process_demo.c
│   └── worker_children.c
├── lab-04/
│   ├── threads_demo.c
│   └── sum_array.c
├── lab-05/
│   ├── scheduler_sim.c
│   └── scheduler_sim.py
└── lab-06/
    ├── race_demo.c
    ├── race_fixed.c
    └── semaphore_demo.c
```
