FROM debian:trixie

ENV DEBIAN_FRONTEND noninteractive

RUN apt-get update

RUN apt-get install -y libsasl2-modules postfix ca-certificates

RUN openssl dhparam -out /etc/postfix/dh_512.pem -2 512
RUN openssl dhparam -out /etc/postfix/dh_1024.pem -2 1024

ENV hostname localhost
RUN openssl genrsa -des3 --passout pass:1111 -out $hostname.key 2048
RUN openssl req -new -passin pass:1111 -key $hostname.key -subj "/C=GB/ST=London/L=London/O=Endurance Control Panel/OU=IT Department/CN=$hostname"  -out $hostname.csr
RUN openssl x509 -req --passin  pass:1111 -days 365 -in $hostname.csr -signkey $hostname.key -out $hostname.cer
RUN openssl rsa --passin pass:1111  -in $hostname.key -out $hostname.key.nopass
RUN mv -f $hostname.key.nopass $hostname.key
RUN openssl req -new -x509 -extensions v3_ca -passout pass:1111 -subj "/C=GB/ST=London/L=London/O=Endurance Control Panel/OU=IT Department/CN=$hostname"  -keyout cakey.pem -out cacert.pem -days 3650
RUN chmod 600 $hostname.key
RUN chmod 600 cakey.pem
RUN cp cacert.pem /etc/ssl/certs/
RUN cp cacert.pem /etc/ssl/certs/localhost.crt
RUN cp localhost.cer /etc/ssl/certs/localhost.crt
RUN cp localhost.key /etc/ssl/private/
RUN echo "/var/run/saslauthd /var/spool/postfix/var/run/saslauthd bind defaults,nodev,noauto,bind 0 0" >>/etc/fstab

COPY master.cf /etc/postfix
COPY main.cf /etc/postfix

CMD ["/usr/sbin/postfix", "start-fg"]