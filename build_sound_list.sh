#! /bin/bash

ntpconverter_path="/Users/studio/dev/appleii/ntpsources/"

    trim(){
        echo $@
    }

ntp_path=$1
startbank=$2

printf "** Automatically generated list $startbank\n"

ntp_filename="$(basename "${ntp_path}")" 
ntp_filename=$(echo $ntp_filename | cut -d"." -f1)
echo "* MOD filename is $ntp_filename"

php ${ntpconverter_path}/ntpconverter.php $ntp_path STREAM_ALLOW > ${ntp_filename}.txt

num_instruments=$(cat $ntp_filename.txt | grep 'NTP Instruments' | cut -d":" -f2)

instrument_data=$(cat $ntp_filename.txt ) #| grep 'name=' )



# echo "$instrument_data"

for instr in $(seq 1 $num_instruments);
do

    name=$(cat ${ntp_filename}.txt  | grep "number=$instr " | cut -d"," -f2 | cut -d"=" -f2 ) #| tr -d "[:blank:]" )
  #  echo "-> $name"
    pointer=$(cat ${ntp_filename}.txt | grep "number=$instr " | cut -d"," -f11 | cut -d"=" -f2| tr -d "[:blank:]" )
    length=$(cat ${ntp_filename}.txt | grep "number=$instr " | cut -d"," -f6 | cut -d"=" -f2| tr -d "[:blank:]" )


    printf "snd_pntr_$name   = ${pointer} + startbank$startbank       ;$instr\n"
    printf "snd_len_$name = ${length}\n"

  #  instr_num=$(echo $line | cut -d"," -f1 | cut -d"=" -f2 `trim $@`)
    #echo $instr_num 
done

printf "\n"
