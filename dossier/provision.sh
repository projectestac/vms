#!/bin/bash

source "/vms/provision/functions.sh"

echo 'Provision Dossier'

rootdir=/dades/dossier
wwwdir=$rootdir/html

# Uploaded files live outside the synced folder, in wp-content/uploads/sites/N
mkdir_777 $rootdir/uploads
if [ -f /git/dossier/sql/files.zip ]; then
    sudo unzip -oq /git/dossier/sql/files.zip -d $rootdir/uploads/
    chown_777 $rootdir/uploads
fi

sudo rm -Rf $wwwdir/wp-content/uploads
sudo ln -s $rootdir/uploads $wwwdir/wp-content/uploads

# wp-config.php and .htaccess are not versioned. They are created from the -dist files only when missing,
# so the provision doesn't overwrite a configuration that has been edited
if [ ! -f $wwwdir/.htaccess ]; then
    sudo cp $wwwdir/.htaccess-dist $wwwdir/.htaccess
fi

if [ ! -f $wwwdir/wp-config.php ]; then
    sudo cp $wwwdir/wp-config-dist.php $wwwdir/wp-config.php
fi

/vms/dossier/import_db.sh global
/vms/dossier/import_db.sh 0
/vms/dossier/import_db.sh 1
/vms/dossier/import_db.sh 2

# The dumps use the domain dossier-virtual.xtec.cat. It must match DOMAIN_CURRENT_SITE in wp-config.php
/vms/dossier/set_domain.sh dossier-virtual.xtec.cat dossier-aws.xtec.cat

# The dumps come from WordPress 4.7: upgrade the database of all the sites
echo 'Upgrading the databases of WordPress...'
pushd $wwwdir > /dev/null || exit
sudo -u apache /usr/local/bin/wp core update-db --network || echo 'ERROR: wp core update-db --network failed'
popd > /dev/null || exit
