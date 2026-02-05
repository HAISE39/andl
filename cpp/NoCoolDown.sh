#!/bin/bash

cpp="No_CoolDown" # Your Cpp Name

su -c chmod 777 /data/local/tmp/$cpp
su -c /data/local/tmp/$cpp
for i in {25..1}
do
   clear
   sleep 1
done
su -c /data/local/tmp/$cpp

