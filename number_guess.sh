#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo Enter your username:
read USERNAME
USERNAME_RESULT=$($PSQL "SELECT username FROM player_data WHERE username='$USERNAME'");
# check if user name exist
if [[ -z $USERNAME_RESULT ]]
# if does not exist, add username to column
  then
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  # request for guess
  echo Guess the secret number between 1 and 1000:
  # generate number
  num=$(( RANDOM % 1000 + 1 )) # generate random number
  echo $num
  # read user input
  read USERGUESS
  # check if it is INT, if not guess again
  while [[ ! "$USERGUESS" =~ ^-?[0-9]+$ ]]
    do
    echo "That is not an integer, guess again:"
    read USERGUESS
    done

  COUNTER=1 # starting counter is zero 
  while [[ $USERGUESS != $num ]]
    do
      if [[ ! "$USERGUESS" =~ ^-?[0-9]+$ ]]
      then
        # check if it is INT, if not guess again
        echo "That is not an integer, guess again:"
        read USERGUESS
      elif [[ $USERGUESS -gt $num ]]
      then
        echo "It's lower than that, guess again:"
        read USERGUESS
        ((COUNTER++))
      else
        echo "It's higher than that, guess again:"
        read USERGUESS
        ((COUNTER++))
      fi
    done
  echo "You guessed it in $COUNTER tries. The secret number was $num. Nice job!"
  # update data on database with username, number of games played, and best guess
  ADD_USERNAME=$($PSQL "INSERT INTO player_data(username) VALUES('$USERNAME')");
  GAMES_PLAYED=1
  UPDATE_GAMES_PLAYED=$($PSQL "UPDATE player_data SET games_played=$GAMES_PLAYED WHERE username='$USERNAME'");
  UPDATE_BEST_GAME=$($PSQL "UPDATE player_data SET best_game=$COUNTER WHERE username='$USERNAME'");

else
  GAMES_PLAYED=$($PSQL "SELECT games_played FROM player_data WHERE username='$USERNAME'");
  BEST_GAME=$($PSQL "SELECT best_game FROM player_data WHERE username='$USERNAME'")
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
  # request for guess
  echo Guess the secret number between 1 and 1000:
  # generate number
  num=$(( RANDOM % 1000 + 1 )) # generate random number
  echo $num
  # read user input
  read USERGUESS

  while [[ ! "$USERGUESS" =~ ^-?[0-9]+$ ]]
    do
    echo "That is not an integer, guess again:"
    read USERGUESS
    done

  COUNTER=1 # starting counter is zero 
  while [[ $USERGUESS != $num ]]
    do
      if [[ ! "$USERGUESS" =~ ^-?[0-9]+$ ]]
      then
        # check if it is INT, if not guess again
        echo "That is not an integer, guess again:"
        read USERGUESS
      elif [[ $USERGUESS -gt $num ]]
      then
        echo "It's lower than that, guess again:"
        read USERGUESS
        ((COUNTER++))
      else
        echo "It's higher than that, guess again:"
        read USERGUESS
        ((COUNTER++))
      fi
    done
  echo "You guessed it in $COUNTER tries. The secret number was $num. Nice job!"
  GAMES_PLAYED=$($PSQL "SELECT games_played FROM player_data WHERE username='$USERNAME'");
  ((GAMES_PLAYED++))
  UPDATE_GAMES_PLAYED=$($PSQL "UPDATE player_data SET games_played=$GAMES_PLAYED WHERE username='$USERNAME'");
  PREV_BEST_GAME=$($PSQL "SELECT best_game FROM player_data WHERE username='$USERNAME'");
  # update data on database with number of games played, and best guess
  if [[ $PREV_BEST_GAME -gt $COUNTER ]]
  then
    UPDATE_BEST_GAME=$($PSQL "UPDATE player_data SET best_game=$COUNTER WHERE username='$USERNAME'");
  fi

fi

