#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=salon --tuples-only -c"

# Fungsi tampilkan layanan secara manual
SHOW_SERVICES() {
  echo "1) cut"
  echo "2) color"
  echo "3) style"
}

# Tampilkan sambutan dan daftar layanan SEBELUM prompt pertama
echo "~~~~~ MY SALON ~~~~~"
echo "Welcome to my salon, how can I help you?"
echo
SHOW_SERVICES
echo

# Minta input service_id
read SERVICE_ID_SELECTED

# Validasi: apakah service_id ada di database?
SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED")

# Jika tidak ada, tampilkan daftar lagi dan minta ulang
if [[ -z $SERVICE_NAME ]]; then
  echo
  echo "I could not find that service. What would you like today?"
  SHOW_SERVICES
  echo
  read SERVICE_ID_SELECTED
  SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED")
fi

# Bersihkan whitespace dari hasil query
SERVICE_NAME=$(echo $SERVICE_NAME | sed 's/ *$//g' | sed 's/^ *//g')

# Input nomor telepon
echo -e "\nEnter your phone number:"
read CUSTOMER_PHONE

# Cek apakah pelanggan sudah ada
CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone = '$CUSTOMER_PHONE'")

# Jika belum ada, minta nama dan tambahkan
if [[ -z $CUSTOMER_NAME ]]; then
  echo -e "\nI don't have a record for that phone number, what's your name?"
  read CUSTOMER_NAME

  # Masukkan ke tabel customers
  INSERT_CUSTOMER_RESULT=$($PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME')")
fi

# Ambil customer_id
CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")
CUSTOMER_ID=$(echo $CUSTOMER_ID | sed 's/ *$//g' | sed 's/^ *//g')

# Minta waktu janji
echo -e "\nWhat time would you like your $SERVICE_NAME, $CUSTOMER_NAME?"
read SERVICE_TIME

# Simpan janji temu
INSERT_APPOINTMENT_RESULT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")

# Konfirmasi
echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."