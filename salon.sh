#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=salon -t --no-align -c"

MAIN_MENU() {
  echo "~~~~~ MY SALON ~~~~~"
  echo
  echo "Welcome to My Salon, how can I help you?"
  echo

  while true
  do
    SERVICES=$($PSQL "SELECT service_id, name FROM services ORDER BY service_id;")

    while IFS='|' read -r SERVICE_ID SERVICE_NAME
    do
      if [[ -n "$SERVICE_ID" ]]
      then
        echo "$SERVICE_ID) $SERVICE_NAME"
      fi
    done <<< "$SERVICES"

    read -r SERVICE_ID_SELECTED

    if [[ ! "$SERVICE_ID_SELECTED" =~ ^[0-9]+$ ]]
    then
      echo
      echo "I could not find that service. What would you like today?"
      continue
    fi

    SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED;")

    if [[ -z "$SERVICE_NAME" ]]
    then
      echo
      echo "I could not find that service. What would you like today?"
      continue
    fi

    break
  done

  echo
  echo "What's your phone number?"
  read -r CUSTOMER_PHONE

  SAFE_PHONE=$(printf "%s" "$CUSTOMER_PHONE" | sed "s/'/''/g")

  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$SAFE_PHONE';")

  if [[ -z "$CUSTOMER_ID" ]]
  then
    echo
    echo "I don't have a record for that phone number, what's your name?"
    read -r CUSTOMER_NAME

    SAFE_NAME=$(printf "%s" "$CUSTOMER_NAME" | sed "s/'/''/g")

    $PSQL "INSERT INTO customers(name, phone)
           VALUES('$SAFE_NAME', '$SAFE_PHONE');" > /dev/null

    CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$SAFE_PHONE';")
  else
    CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE customer_id=$CUSTOMER_ID;")
  fi

  echo
  echo "What time would you like your $SERVICE_NAME, $CUSTOMER_NAME?"
  read -r SERVICE_TIME

  SAFE_TIME=$(printf "%s" "$SERVICE_TIME" | sed "s/'/''/g")

  $PSQL "INSERT INTO appointments(customer_id, service_id, time)
         VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SAFE_TIME');" > /dev/null

  echo
  echo "I have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
}

MAIN_MENU
