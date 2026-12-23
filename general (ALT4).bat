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

--blob=rnd:0x65fb36f5685413474ca6e43e04e205da18008287a513b99298e36a28b53a5e ^
--blob=quic_google:@"%BIN%quic_initial_www_google_com.bin" ^
--blob=discord_udp:@"%BIN%ACTIVE_DISCORD_UDP.bin" ^
--blob=tls_google:@"%BIN%tls_clienthello_www_google_com.bin" ^
--blob=stun1:@"%BIN%stun.bin" ^
--blob=game_udp:@"%BIN%ACTIVE_GAME_UDP.bin" ^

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
--lua-desync=fake:blob=quic_google:repeats=6 ^
--new ^

--name="Discord Voice" ^
--filter-udp=19294-19344,50000-50100 ^
--filter-l7=discord,stun ^
--payload=discord_ip_discovery,stun ^
--lua-desync=fake:blob=discord_udp:repeats=6 ^
--new ^

--name="Discord Media" ^
--filter-tcp=2053,2083,2087,2096,8443 ^
--hostlist-domains=discord.media ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=stun1:repeats=6:tcp_seq=-10000:tcp_ack=-66000:tcp_ts_up ^
--lua-desync=fake:blob=tls_google:repeats=6:tcp_seq=-10000:tcp_ack=-66000:tcp_ts_up ^
--lua-desync=multisplit:pos=sld,sld+3,endhost-1:seqovl=670:seqovl_pattern=tls_google ^
--new ^

--name="Youtube" ^
--filter-tcp=443 ^
--hostlist="%LISTS%list-google.txt" ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=rnd:repeats=11:tcp_seq=-10000:tcp_ack=-66000:tcp_ts_up:ip_id=zero ^
--lua-desync=fake:blob=tls_google:repeats=6:tcp_seq=-10000:tcp_ack=-66000:tcp_ts_up:ip_id=zero ^
--lua-desync=multisplit:pos=1,sld,sld+3,endhost-1:seqovl=670:seqovl_pattern=tls_google ^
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
--lua-desync=fake:blob=stun1:repeats=6:tcp_seq=-10000:tcp_ack=-66000:tcp_ts_up ^
--lua-desync=fake:blob=tls_google:repeats=6:tcp_seq=-10000:tcp_ack=-66000:tcp_ts_up ^
--lua-desync=multisplit:pos=sld,sld+3,endhost-1:seqovl=670:seqovl_pattern=tls_google ^
--payload=http_req ^
--lua-desync=fake:blob=tls_google:repeats=6:tcp_seq=-10000:tcp_ack=-66000:tcp_ts_up ^
--new ^

--name="IP Quic" ^
--filter-udp=443 ^
--ipset="%LISTS%ipset-all.txt" ^
--hostlist-exclude="%LISTS%list-exclude.txt" ^
--hostlist-exclude="%LISTS%list-exclude-user.txt" ^
--ipset-exclude="%LISTS%ipset-exclude.txt" ^
--ipset-exclude="%LISTS%ipset-exclude-user.txt" ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=6 ^
--new ^

--name="IP TLS" ^
--filter-tcp=80,443,8443 ^
--ipset="%LISTS%ipset-all.txt" ^
--hostlist-exclude="%LISTS%list-exclude.txt" ^
--hostlist-exclude="%LISTS%list-exclude-user.txt" ^
--ipset-exclude="%LISTS%ipset-exclude.txt" ^
--ipset-exclude="%LISTS%ipset-exclude-user.txt" ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=stun1:repeats=6:tcp_seq=-10000:tcp_ack=-66000:tcp_ts_up ^
--lua-desync=fake:blob=tls_google:repeats=6:tcp_seq=-10000:tcp_ack=-66000:tcp_ts_up ^
--lua-desync=multisplit:pos=sld,sld+3,endhost-1:seqovl=670:seqovl_pattern=tls_google ^
--payload=http_req ^
--lua-desync=fake:blob=tls_google:repeats=6:tcp_seq=-10000:tcp_ack=-66000:tcp_ts_up ^
--new ^

--name="Photonengine UDP" ^
--filter-udp=5055,5056,27001,27002 ^
--out-range=-n4 ^
--payload=all ^
--lua-desync=fake:blob=game_udp:repeats=12:payload=all ^
--new ^

--name="GameFilter TCP" ^
--filter-tcp=%GameFilterTCP% ^
--ipset="%LISTS%ipset-all.txt" ^
--ipset-exclude="%LISTS%ipset-exclude.txt" ^
--ipset-exclude="%LISTS%ipset-exclude-user.txt" ^
--out-range=d1-d3 ^
--payload=tls_client_hello,unknown ^
--lua-desync=fake:blob=stun1:repeats=6:tcp_seq=-10000:tcp_ack=-66000:tcp_ts_up:payload=tls_client_hello,unknown ^
--lua-desync=fake:blob=tls_google:repeats=6:tcp_seq=-10000:tcp_ack=-66000:tcp_ts_up:payload=tls_client_hello,unknown ^
--lua-desync=multisplit:pos=sld,sld+3,endhost-1:seqovl=670:seqovl_pattern=tls_google:payload=tls_client_hello ^
--payload=http_req ^
--lua-desync=fake:blob=tls_google:repeats=6:tcp_seq=-10000:tcp_ack=-66000:tcp_ts_up ^
--new ^

--name="GameFilter UDP" ^
--filter-udp=%GameFilterUDP% ^
--ipset="%LISTS%ipset-all.txt" ^
--ipset-exclude="%LISTS%ipset-exclude.txt" ^
--ipset-exclude="%LISTS%ipset-exclude-user.txt" ^
--out-range=-n2 ^
--payload=all ^
--lua-desync=fake:blob=game_udp:repeats=10:payload=all
