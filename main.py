import pandas as pd
import matplotlib.pyplot as plt
from sqlalchemy import create_engine
import matplotlib

# Настройка для стабильной отрисовки (если окна зависают)
matplotlib.use('Agg') # Сначала сохраняем в файл, потом пробуем показать

# Подключение к БД
DB_URL = 'postgresql://postgres:123456@localhost:5432/pharmacy_db'
engine = create_engine(DB_URL)

# 1. ЧТЕНИЕ ДАННЫХ (Этап 2.1)
# Используем двойные кавычки для таблиц, чтобы избежать ошибок регистра
query = """
SELECT s.*, m.name as med_name, c.name as cat_name, m.price, m.cost_price 
FROM "sales" s
JOIN "medicines" m ON s.medicine_id = m.id
JOIN "categories" c ON m.category_id = c.id
"""
try:
    df = pd.read_sql(query, engine)
except Exception as e:
    print(f"❌ Ошибка при чтении данных: {e}")
    exit()

# ОЧИСТКА И ПОДГОТОВКА (Этап 2.5)
df['sale_date'] = pd.to_datetime(df['sale_date'])
df = df.sort_values('sale_date')

# --- ВИЗУАЛИЗАЦИЯ (Этап 3) ---

fig = plt.figure(figsize=(16, 12))
plt.subplots_adjust(hspace=0.5, wspace=0.3)

# 1. Line Chart: Динамика выручки
plt.subplot(3, 2, 1)
daily_sales = df.groupby('sale_date')['total_amount'].sum()
rolling_sales = daily_sales.rolling(window=7).mean()
plt.plot(daily_sales.index, daily_sales.values, alpha=0.3, label='Ежедневно', color='blue')
plt.plot(rolling_sales.index, rolling_sales.values, color='red', linewidth=2, label='7-дн. среднее')
plt.title('Тренд выручки', fontsize=12)
plt.grid(True, linestyle='--', alpha=0.7)
plt.legend()

# 2. Bar Chart: Топ-5 лекарств
plt.subplot(3, 2, 2)
top_meds = df.groupby('med_name')['quantity'].sum().nlargest(5)
top_meds.plot(kind='bar', color='teal', edgecolor='black')
plt.title('Топ-5 лекарств (кол-во)', fontsize=12)
plt.xticks(rotation=45)
plt.grid(axis='y', alpha=0.3)

# 3. Pie Chart: Доли категорий
plt.subplot(3, 2, 3)
cat_shares = df.groupby('cat_name')['total_amount'].sum()
plt.pie(cat_shares, labels=cat_shares.index, autopct='%1.1f%%', startangle=140, colors=plt.cm.Paired.colors)
plt.title('Выручка по категориям', fontsize=12)

# 4. Scatter Plot: Цена vs Количество
plt.subplot(3, 2, 4)
plt.scatter(df['price'], df['quantity'], alpha=0.4, c='darkgreen', edgecolors='white')
plt.title('Связь цены и объема продаж', fontsize=12)
plt.xlabel('Цена (₸)')
plt.ylabel('Кол-во в чеке')
plt.grid(True, alpha=0.3)

# 5. Histogram: Распределение сумм чеков
plt.subplot(3, 2, 5)
plt.hist(df['total_amount'], bins=25, color='darkorange', edgecolor='black', alpha=0.8)
plt.title('Распределение сумм заказов', fontsize=12)
plt.xlabel('Сумма чека')
plt.grid(axis='y', alpha=0.3)

# СОХРАНЕНИЕ И ПОКАЗ
plt.tight_layout()
plt.savefig('pharmacy_analytics.png', dpi=300)
print("✅ Графики успешно сохранены в файл: pharmacy_analytics.png")

# Пытаемся показать окно (если не сработает из-за версии Python, код просто пойдет дальше)
try:
    matplotlib.use('TkAgg') # Переключаемся обратно для вывода окна
    plt.show()
except:
    print("⚠️ Не удалось открыть окно графиков (возможно, из-за настроек системы), но файл сохранен.")

# --- АНАЛИТИЧЕСКИЕ ВЫЧИСЛЕНИЯ (Этап 2.3, 2.4) ---

# Сводная таблица по месяцам
monthly_pivot = df.pivot_table(index=df['sale_date'].dt.to_period('M'),
                               columns='cat_name',
                               values='total_amount',
                               aggfunc='sum').fillna(0)

# Процентное изменение выручки
monthly_total = df.groupby(df['sale_date'].dt.to_period('M'))['total_amount'].sum()
pct_change = monthly_total.pct_change() * 100

print("\n--- СВОДНАЯ ТАБЛИЦА (ВЫРУЧКА ПО МЕСЯЦАМ) ---")
print(monthly_pivot)

print("\n--- ДИНАМИКА ПРИРОСТА ВЫРУЧКИ (%) ---")
for month, change in pct_change.items():
    if pd.notnull(change):
        print(f"{month}: {change:+.2f}%")
    else:
        print(f"{month}: Базовый месяц")