#!/bin/bash

source "/vms/provision/functions.sh"

echo 'Provision Àgora'

rootdir=/dades
wwwdir=$rootdir/html
datadir=$rootdir/data
localdatadir=$rootdir/localdata
git=/git/agora
passbcrypt=$(htpasswd -bnBC 10 "" $pass | tr -d ':\n')

# Laravel-based Portal
create_mysql_db "portal"

cp $wwwdir/portal/.env.example $wwwdir/portal/.env
sudo sed -i "s/DB_PASSWORD=/DB_PASSWORD=agora/" $wwwdir/portal/.env

pushd $wwwdir/portal > /dev/null || exit

# Run an artisan command quietly, but show its output if it fails
function artisan {
    local output
    if ! output=$(sudo php artisan "$@" --no-interaction 2>&1); then
        echo "ERROR: php artisan $* failed:"
        echo "$output"
        return 1
    fi
}

# bootstrap/cache lives in the synced folder, so it may hold stale caches
# from a previous VM. Remove them so every command reads the fresh .env.
sudo rm -f bootstrap/cache/*.php

artisan key:generate --force

# Fallback: make sure APP_KEY is really set, whatever happened above
if ! grep -qE '^APP_KEY=base64:.+' .env; then
    echo "APP_KEY not set by artisan, generating it with openssl"
    appkey="base64:$(openssl rand -base64 32)"
    if grep -q '^APP_KEY=' .env; then
        sudo sed -i "s|^APP_KEY=.*|APP_KEY=$appkey|" .env
    else
        echo "APP_KEY=$appkey" | sudo tee -a .env > /dev/null
    fi
fi

artisan migrate:fresh --seed --force
artisan optimize:clear
artisan config:cache

if ! grep -qE "'key' => 'base64:.+'" bootstrap/cache/config.php; then
    echo "ERROR: Portal config cache has no APP_KEY"
fi
popd > /dev/null || exit

# App cache directory must be writable
chown_777 $wwwdir/portal/bootstrap/cache
chown_777 $wwwdir/portal/storage

# Data docs
mkdir_777 $datadir
sudo cp -R $git/data/* $datadir
chown_777 $datadir

# Temporary directory for uploading large files.
mkdir_777 $datadir/portaldata/tmp

mkdir_777 $localdatadir/syncdata
mkdir_777 $localdatadir/localmuc

sudo cp $wwwdir/config/.htaccess-dist $wwwdir/config/.htaccess
sudo cp $wwwdir/config/env-config-dist.php $wwwdir/config/env-config.php
sudo cp $wwwdir/config/sync-config-dist.sh $wwwdir/config/sync-config.sh
chmod +x $wwwdir/config/sync.sh $wwwdir/config/sync-config.sh
htpasswd -nbB xtecadmin "$pass" > $wwwdir/config/.htpasswd
sudo cp $wwwdir/.htaccess-dist $wwwdir/.htaccess

# Set password
sudo sed -i "s/\['userpwd'\] = ''/\['userpwd'\] = '$pass'/" $wwwdir/config/env-config.php
sudo sed -i "s#\['password'\] = ''#\['password'\] = '$passbcrypt'#" $wwwdir/config/env-config.php

# Update wordpress/.htaccess if it exists (vagrant up using existing code)
if [ -f "$wwwdir/wordpress/.htaccess" ]; then sudo chmod 666 $wwwdir/wordpress/.htaccess; fi
sudo cp $wwwdir/wordpress/.htaccess-dist $wwwdir/wordpress/.htaccess
chmod 444 $wwwdir/wordpress/.htaccess

# Create the sites
/vms/agora/create_moodle.sh usu1 centre-1 $rootdir pri
/vms/agora/create_moodle.sh usu2 centre-2 $rootdir sec
/vms/agora/create_moodle.sh usu3 centre-3 $rootdir pri
/vms/agora/create_moodle.sh usu4 centre-4 $rootdir sec

/vms/agora/create_nodes.sh usu1 centre-1 $rootdir pri usu12 nodes-pre.educaciodigital.cat
/vms/agora/create_nodes.sh usu2 centre-2 $rootdir sec usu13 nodes-pre.educaciodigital.cat
/vms/agora/create_nodes.sh usu3 centre-3 $rootdir cfa usu14 nodes-pre.educaciodigital.cat
/vms/agora/create_nodes.sh usu4 centre-4 $rootdir eoi usu15 eoi-pre.educaciodigital.cat
/vms/agora/create_nodes.sh usu5 centre-5 $rootdir zer usu16 nodes-pre.educaciodigital.cat
/vms/agora/create_nodes.sh usu6 centre-6 $rootdir creda usu11 pwc-int.educacio.intranet/agora
/vms/agora/create_nodes.sh usu7 centre-7 $rootdir cda usu4 pwc-int.educacio.intranet/agora
/vms/agora/create_nodes.sh usu8 centre-8 $rootdir ssee usu5 pwc-int.educacio.intranet/agora
/vms/agora/create_nodes.sh usu9 centre-9 $rootdir pro usu19 projectes-pre.educaciodigital.cat
/vms/agora/create_nodes.sh usu10 centre-10 $rootdir form usu21 nodes-pre.educaciodigital.cat

# Copy index file
cp /vms/web/index.php /$wwwdir

# Configure directories for application data files
mkdir_777 $datadir/portaldata/data/nodes # Creates "portaldata/data/nodes/"
sudo cp /git/agora/dump/masternodes*.sql $datadir/portaldata/data/nodes
sudo cp /git/agora/dump/masternodes*.zip $datadir/portaldata/data/nodes
mkdir_777 $datadir/portaldata/data/moodle
sudo cp /git/agora/dump/mastermoodle*.sql $datadir/portaldata/data/moodle
sudo cp /git/agora/dump/mastermoodle*.zip $datadir/portaldata/data/moodle
mkdir_777 $datadir/portaldata/data/moodle2
mkdir_777 $datadir/moodledata/usu1/repository/files
mkdir_777 $datadir/moodledata/usu2/repository/files
mkdir_777 $datadir/moodledata/usu3/repository/files
mkdir_777 $datadir/moodledata/usu4/repository/files

# Move storage directory to data directory
#sudo mv $wwwdir/portal/storage $datadir/portaldata/
#ln -s $datadir/portaldata/storage $wwwdir/portal/storage

# Recursively set permissions for the data directory
chown_777 $datadir/portaldata
