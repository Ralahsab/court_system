#!/bin/bash
echo "🚀 بدء إعداد نظام المحكمة الذكي..."

# إنشاء بيئة افتراضية
python3 -m venv venv
source venv/bin/activate

echo "📦 تثبيت المكتبات المطلوبة..."
pip install django djangorestframework psycopg2-binary python-dotenv requests minio djangorestframework-simplejwt

# إنشاء مشروع Django
django-admin startproject court_backend .
django-admin startapp core

# إعداد قاعدة البيانات PostgreSQL
echo "🗄️ تهيئة قاعدة البيانات..."
psql -U postgres -c "CREATE DATABASE court_db;"
psql -U postgres -c "CREATE USER court WITH PASSWORD 'strong_pass';"
psql -U postgres -c "GRANT ALL PRIVILEGES ON DATABASE court_db TO court;"

# تهيئة MinIO عبر Docker
echo "☁️ تشغيل MinIO للأرشفة..."
docker run -d -p 9000:9000 -p 9001:9001 \
  -e "MINIO_ROOT_USER=minio" \
  -e "MINIO_ROOT_PASSWORD=minio123" \
  -v ~/minio_data:/data \
  --name court_minio \
  quay.io/minio/minio server /data --console-address ":9001"

# إنشاء مجلدات المشروع
mkdir -p core/services core/migrations uploads logs

# إنشاء ملف البيئة
echo "🧾 إنشاء ملف البيئة .env..."
cat <<EOF > .env
DB_NAME=court_db
DB_USER=court
DB_PASS=strong_pass
DB_HOST=127.0.0.1
MINIO_ENDPOINT=127.0.0.1:9000
MINIO_ACCESS_KEY=minio
MINIO_SECRET_KEY=minio123
MINIO_BUCKET=court-archive
MINIO_USE_SSL=False
SMS_URL=http://sms.local/api/send
SMS_TOKEN=token
EOF

echo "✅ تم إعداد النظام بنجاح!"
