# Skip /32 aliases used for retired endpoints.
IP_ADDRESS=$(/sbin/ip -o -4 addr show dev eno2 scope global | awk 'split($4, address, "/") == 2 && address[2] < 32 { print address[1]; exit }')
if [ -z "$IP_ADDRESS" ]; then
    echo "No IPv4 LAN address found on eno2" >&2
    exit 1
fi

cp /secrets/certs/* nginx/filesystem/etc/nginx/certs
docker compose build --build-arg "IP_ADDRESS=$IP_ADDRESS"
if [ "$?" != "0" ]; then exit 1; fi

docker compose down
docker compose up -d
