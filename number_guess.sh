#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo "Enter your username:"
read USERNAME_INPUT
 
USER_ROW=$($PSQL "SELECT games_played, best_game FROM users WHERE username='$USERNAME_INPUT'")
 
if [[ -z $USER_ROW ]]
then
  INSERT_USER_RESULT=$($PSQL "INSERT INTO users(username, games_played, best_game) VALUES('$USERNAME_INPUT', 0, NULL)")
  echo "Welcome, $USERNAME_INPUT! It looks like this is your first time here."
else
  GAMES_PLAYED=$(echo $USER_ROW | cut -d '|' -f 1)
  BEST_GAME=$(echo $USER_ROW | cut -d '|' -f 2)
  echo "Welcome back, $USERNAME_INPUT! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

SECRET_NUMBER=$(( $RANDOM % 1000 + 1 ))
GUESS_COUNT=0
 
echo "Guess the secret number between 1 and 1000:"
read GUESS
 
GUESS_COUNT=$((GUESS_COUNT + 1))
 
while [[ $GUESS != $SECRET_NUMBER ]]
do
  if ! [[ $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
  elif [[ $GUESS -gt $SECRET_NUMBER ]]
  then
    echo "It's lower than that, guess again:"
  elif [[ $GUESS -lt $SECRET_NUMBER ]]
  then
    echo "It's higher than that, guess again:"
  fi
 
  read GUESS
 
  if [[ $GUESS =~ ^[0-9]+$ ]]
  then
    GUESS_COUNT=$((GUESS_COUNT + 1))
  fi
done
 
echo "You guessed it in $GUESS_COUNT tries. The secret number was $SECRET_NUMBER. Nice job!"

NEW_GAMES_PLAYED=$((GAMES_PLAYED + 1))

if [[ -z $BEST_GAME ]] || [[ $GUESS_COUNT -lt $BEST_GAME ]]
then
  UPDATE_RESULT=$($PSQL "UPDATE users SET games_played = $NEW_GAMES_PLAYED, best_game = $GUESS_COUNT WHERE username='$USERNAME_INPUT'")
else
  UPDATE_RESULT=$($PSQL "UPDATE users SET games_played = $NEW_GAMES_PLAYED WHERE username='$USERNAME_INPUT'")
fi
