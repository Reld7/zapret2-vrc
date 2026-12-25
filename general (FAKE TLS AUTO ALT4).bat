@echo off
chcp 65001 > nul
:: 65001 - UTF-8

cd /d "%~dp0"
call service.bat status_zapret
call service.bat check_updates
call service.bat load_game_filter
call service.bat load_youtube_ws
call service.bat load_user_lists
echo:

set "BIN=%~dp0bin\"
set "LISTS=%~dp0lists\"
set "WD=%~dp0windivert.filter\"
set "LUA=%~dp0lua\"
cd /d %BIN%

start "zapret2: %~n0" /min "%BIN%winws2.exe" %YoutubeWSOptions% ^

--lua-init=@"%LUA%zapret-lib.lua" ^
--lua-init=@"%LUA%zapret-antidpi.lua" ^
--lua-init=@"%LUA%zapret-auto.lua" ^

--blob=quic_google:@"%BIN%quic_initial_www_google_com.bin" ^
--blob=discord_udp:@"%BIN%ACTIVE_DISCORD_UDP.bin" ^
--blob=tls_google:@"%BIN%tls_clienthello_www_google_com.bin" ^
--blob=quic_yandex:@"%BIN%quic_initial_quic_egress_yandex_net_no_kyber_ff.bin" ^
--blob=game_udp:@"%BIN%ACTIVE_GAME_UDP.bin" ^
--blob=zero4:0x00000000 ^

--wf-tcp-out=80,443,2053,2083,2087,2096,8443,%GameFilterTCP% ^
--wf-udp-out=443,19294-19344,50000-50100,%GameFilterUDP% ^
--wf-raw-part=@"%WD%windivert_part.vrchat.txt" ^

%YoutubeWSProfile% ^
--name="Domain Quic" ^
--filter-udp=443 ^
--hostlist="%LISTS%list-general.txt" ^
--hostlist="%LISTS%list-general-user.txt" ^
--hostlist-exclude="%LISTS%list-exclude.txt" ^
--hostlist-exclude="%LISTS%list-exclude-user.txt" ^
--ipset-exclude="%LISTS%ipset-exclude.txt" ^
--ipset-exclude="%LISTS%ipset-exclude-user.txt" ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_yandex:repeats=8 ^
--new ^

--name="Discord Voice" ^
--filter-udp=19294-19344,50000-50100 ^
--filter-l7=discord,stun ^
--payload=discord_ip_discovery,stun ^
--lua-desync=fake:blob=discord_udp:repeats=8 ^
--new ^

--name="Discord Media" ^
--filter-tcp=2053,2083,2087,2096,8443 ^
--hostlist-domains=discord.media ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=zero4:repeats=6:tcp_seq=-10000:tcp_ack=-66000:tcp_ts_up:ip_id=zero ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=www.google.com:repeats=5:tcp_seq=-10000:tcp_ack=-66000:tcp_ts_up:ip_id=zero ^
--lua-desync=multisplit:pos=sld,sld+3,endhost-1:seqovl=600:seqovl_pattern=tls_google:ip_id=zero ^
--new ^

--name="Youtube" ^
--filter-tcp=443 ^
--hostlist="%LISTS%list-google.txt" ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=zero4:repeats=6:tcp_seq=-10000:tcp_ack=-66000:tcp_ts_up:ip_id=zero ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=www.google.com:repeats=5:tcp_seq=-10000:tcp_ack=-66000:tcp_ts_up:ip_id=zero ^
--lua-desync=multisplit:pos=sld,sld+3,endhost-1:seqovl=600:seqovl_pattern=tls_google:ip_id=zero ^
--new ^

--name="Domain TLS" ^
--filter-tcp=80,443 ^
--hostlist="%LISTS%list-general.txt" ^
--hostlist="%LISTS%list-general-user.txt" ^
--hostlist-exclude="%LISTS%list-exclude.txt" ^
--hostlist-exclude="%LISTS%list-exclude-user.txt" ^
--ipset-exclude="%LISTS%ipset-exclude.txt" ^
--ipset-exclude="%LISTS%ipset-exclude-user.txt" ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=zero4:repeats=6:tcp_seq=-10000:tcp_ack=-66000:tcp_ts_up:ip_id=zero ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=www.google.com:repeats=5:tcp_seq=-10000:tcp_ack=-66000:tcp_ts_up:ip_id=zero ^
--lua-desync=multidisorder:pos=1,midsld ^
--payload=http_req ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=www.google.com:repeats=6:tcp_seq=-10000:tcp_ack=-66000:tcp_ts_up:ip_id=zero ^
--lua-desync=multidisorder:pos=1,midsld ^
--new ^

--name="IP Quic" ^
--filter-udp=443 ^
--ipset="%LISTS%ipset-all.txt" ^
--hostlist-exclude="%LISTS%list-exclude.txt" ^
--hostlist-exclude="%LISTS%list-exclude-user.txt" ^
--ipset-exclude="%LISTS%ipset-exclude.txt" ^
--ipset-exclude="%LISTS%ipset-exclude-user.txt" ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=11 ^
--new ^

--name="IP TLS" ^
--filter-tcp=80,443,8443 ^
--ipset="%LISTS%ipset-all.txt" ^
--hostlist-exclude="%LISTS%list-exclude.txt" ^
--hostlist-exclude="%LISTS%list-exclude-user.txt" ^
--ipset-exclude="%LISTS%ipset-exclude.txt" ^
--ipset-exclude="%LISTS%ipset-exclude-user.txt" ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=zero4:repeats=6:tcp_seq=-10000:tcp_ack=-66000:tcp_ts_up:ip_id=zero ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=www.google.com:repeats=5:tcp_seq=-10000:tcp_ack=-66000:tcp_ts_up:ip_id=zero ^
--lua-desync=multidisorder:pos=1,midsld ^
--payload=http_req ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=www.google.com:repeats=6:tcp_seq=-10000:tcp_ack=-66000:tcp_ts_up:ip_id=zero ^
--lua-desync=multidisorder:pos=1,midsld ^
--new ^

--name="Photonengine UDP" ^
--filter-udp=5055,5056,27001,27002 ^
--out-range=-d4 ^
--payload=all ^
--lua-desync=fake:blob=game_udp:repeats=12:payload=all ^
--new ^

--name="GameFilter TCP" ^
--filter-tcp=%GameFilterTCP% ^
--ipset="%LISTS%ipset-all.txt" ^
--ipset-exclude="%LISTS%ipset-exclude.txt" ^
--ipset-exclude="%LISTS%ipset-exclude-user.txt" ^
--out-range=d1-d4 ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=zero4:repeats=6:tcp_seq=-10000:tcp_ack=-66000:tcp_ts_up:ip_id=zero ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=www.google.com:repeats=5:tcp_seq=-10000:tcp_ack=-66000:tcp_ts_up:ip_id=zero ^
--lua-desync=multidisorder:pos=1,midsld ^
--payload=http_req ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=www.google.com:repeats=6:tcp_seq=-10000:tcp_ack=-66000:tcp_ts_up:ip_id=zero ^
--lua-desync=multidisorder:pos=1,midsld ^
--payload=unknown ^
--lua-desync=fake:blob=zero4:repeats=6:tcp_seq=-10000:tcp_ack=-66000:tcp_ts_up:ip_id=zero:payload=unknown ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=www.google.com:repeats=5:tcp_seq=-10000:tcp_ack=-66000:tcp_ts_up:ip_id=zero:payload=unknown ^
--new ^

--name="GameFilter UDP" ^
--filter-udp=%GameFilterUDP% ^
--ipset="%LISTS%ipset-all.txt" ^
--ipset-exclude="%LISTS%ipset-exclude.txt" ^
--ipset-exclude="%LISTS%ipset-exclude-user.txt" ^
--out-range=-n2 ^
--payload=all ^
--lua-desync=fake:blob=game_udp:repeats=10:payload=all
