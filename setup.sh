# abort on any error or undefined variable
set -eux

apk add --no-cache gcc g++ make gmp-dev mpfr-dev mpc1-dev bash git python3 shadow sed
chsh -s /bin/bash
apk del --no-cache shadow

rm /usr/bin/lto-dump
