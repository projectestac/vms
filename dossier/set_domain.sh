#!/bin/bash

# Changes the domain of Dossier in the databases, from the domain in the dumps to the domain of the VM.
# Call example: /vms/dossier/set_domain.sh dossier-virtual.xtec.cat dossier-aws.xtec.cat

source "/vms/provision/functions.sh"

olddomain=$1
newdomain=$2
wwwdir=/dades/dossier/html

if [ -z "$olddomain" ] || [ -z "$newdomain" ]; then
    echo "Usage: $0 <old domain> <new domain>" >&2
    exit 1
fi

if [ "$olddomain" == "$newdomain" ]; then
    echo "The domain is already $newdomain"
    exit 0
fi

echo "Changing the domain from $olddomain to $newdomain..."

# The network and the sites are found by their domain, so WP-CLI can't load WordPress until they are changed
execute_in_mysql "UPDATE dossier_global.wp_site SET domain = '$newdomain' WHERE domain = '$olddomain'"
execute_in_mysql "UPDATE dossier_global.wp_blogs SET domain = '$newdomain' WHERE domain = '$olddomain'"

# The rest of the occurrences, also inside serialized data. It goes site by site because LudicrousDB keeps the tables
# of the sites in different databases, so the option --network of WP-CLI can't find them
pushd $wwwdir > /dev/null || exit 1
# The field url of "wp site list" is the option home, which still has the old domain, so the URL is built from the
# domain and the path of wp_blogs, which have already been changed
for url in $(sudo -u apache /usr/local/bin/wp site list --fields=domain,path --format=csv | tail -n +2 | tr -d ','); do
    sudo -u apache /usr/local/bin/wp search-replace "$olddomain" "$newdomain" --url="$url" --skip-columns=guid \
        --report-changed-only || echo "ERROR: search-replace failed in $url"
done
popd > /dev/null || exit 1
