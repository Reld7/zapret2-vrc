@echo off
chcp 65001 > nul
:: 65001 - UTF-8

cd /d "%~dp0"
call service.bat status_zapret
call service.bat check_updates
call service.bat load_game_filter
call service.bat load_user_lists
echo:

set "BIN=%~dp0bin\"
set "LISTS=%~dp0lists\"
set "WD=%~dp0windivert.filter\"
set "LUA=%~dp0lua\"
cd /d %BIN%

start "zapret2: %~n0" /min "%BIN%winws2.exe" --wf-tcp-empty=1 --ipcache-hostname=1 --wf-udp-in=53 --wf-filter-lan=0 ^

--lua-init=@"%LUA%zapret-lib.lua" ^
--lua-init=@"%LUA%zapret-antidpi.lua" ^
--lua-init=@"%LUA%zapret-auto.lua" ^
--lua-init=@"%LUA%wssize-compensate.lua" ^

--blob=zero4:0x00000000 ^
--blob=quic_google:@"%BIN%quic_initial_www_google_com.bin" ^
--blob=discord_udp:@"%BIN%ACTIVE_DISCORD_UDP.bin" ^
--blob=tls_google:@"%BIN%tls_clienthello_www_google_com.bin" ^
--blob=tls_okcdn:@"%BIN%tls_clienthello_api_okcdn_ru_no_kyber_ff.bin" ^
--blob=tls_gov:@"%BIN%tls_clienthello_lk_zakupki_gov_ru_no_kyber_gost_yandex.bin" ^
--blob=tls_gov_kyber:@"%BIN%tls_clienthello_zakupki_gov_ru_kyber_gost_yandex.bin" ^
--blob=stun1:@"%BIN%stun.bin" ^
--blob=stun2:@"%BIN%stun2.bin" ^
--blob=quic_okcdn:@"%BIN%quic_initial_api_okcdn_ru_no_kyber_openssl.bin" ^
--blob=game_udp:@"%BIN%ACTIVE_GAME_UDP.bin" ^

--wf-tcp-out=80,443,2053,2083,2087,2096,8443,%GameFilterTCP% ^
--wf-udp-out=443,19294-19344,50000-50100,%GameFilterUDP% ^
--wf-raw-part=@"%WD%windivert_part.vrchat.txt" ^

--name="Domain Quic" ^
--filter-udp=443 ^
--hostlist="%LISTS%list-general.txt" ^
--hostlist="%LISTS%list-general-user.txt" ^
--hostlist-exclude="%LISTS%list-exclude.txt" ^
--hostlist-exclude="%LISTS%list-exclude-user.txt" ^
--ipset-exclude="%LISTS%ipset-exclude.txt" ^
--ipset-exclude="%LISTS%ipset-exclude-user.txt" ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=7 ^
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
--lua-desync=fake:blob=stun2:repeats=8:tcp_ts=-600000 ^
--lua-desync=fake:blob=tls_okcdn:repeats=8:tcp_ts=-600000 ^
--lua-desync=multisplit:pos=1:seqovl=672:seqovl_pattern=tls_okcdn ^
--new ^

--name="Googlevideo" ^
--filter-tcp=443 ^
--hostlist-domains=googlevideo.com ^
--payload=all ^
--in-range=-s1 ^
--lua-desync=wssize_compensate ^
--in-range=x ^
--lua-desync=wssize:wsize=1:scale=1 ^
--payload=tls_client_hello ^
--lua-desync=multidisorder:pos=1,midsld-1:ip_id=zero ^
--new ^

--name="Youtube" ^
--filter-tcp=443 ^
--hostlist="%LISTS%list-google.txt" ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=www.google.com:repeats=11:tcp_seq=-10000:tcp_ack=-66000:tcp_ts_up:ip_id=zero ^
--lua-desync=multisplit:pos=sld,sld+3,endhost-1:seqovl=670:seqovl_pattern=tls_google:ip_id=zero ^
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
--lua-desync=fake:blob=stun2:repeats=8:tcp_ts=-600000 ^
--lua-desync=fake:blob=tls_okcdn:repeats=8:tcp_ts=-600000 ^
--lua-desync=multisplit:pos=1:seqovl=672:seqovl_pattern=tls_okcdn ^
--payload=http_req ^
--lua-desync=fake:blob=tls_okcdn:repeats=8:tcp_ts=-600000 ^
--lua-desync=multisplit:pos=1:seqovl=672:seqovl_pattern=tls_okcdn ^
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
--lua-desync=fake:blob=stun2:repeats=8:tcp_ts=-600000 ^
--lua-desync=fake:blob=tls_okcdn:repeats=8:tcp_ts=-600000 ^
--lua-desync=multisplit:pos=1:seqovl=672:seqovl_pattern=tls_okcdn ^
--payload=http_req ^
--lua-desync=fake:blob=tls_okcdn:repeats=8:tcp_ts=-600000 ^
--lua-desync=multisplit:pos=1:seqovl=672:seqovl_pattern=tls_okcdn ^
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
--out-range=-d4 ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=stun2:repeats=8:tcp_ts=-600000 ^
--lua-desync=fake:blob=tls_okcdn:repeats=8:tcp_ts=-600000 ^
--lua-desync=multisplit:pos=1:seqovl=672:seqovl_pattern=tls_okcdn ^
--payload=http_req ^
--lua-desync=fake:blob=tls_okcdn:repeats=8:tcp_ts=-600000 ^
--lua-desync=multisplit:pos=1:seqovl=672:seqovl_pattern=tls_okcdn ^
--payload=unknown ^
--lua-desync=fake:blob=stun2:repeats=8:tcp_ts=-600000:payload=unknown ^
--lua-desync=fake:blob=tls_okcdn:repeats=8:tcp_ts=-600000:payload=unknown ^
--new ^

--name="GameFilter UDP" ^
--filter-udp=%GameFilterUDP% ^
--ipset="%LISTS%ipset-all.txt" ^
--ipset-exclude="%LISTS%ipset-exclude.txt" ^
--ipset-exclude="%LISTS%ipset-exclude-user.txt" ^
--out-range=-n4 ^
--payload=all ^
--lua-desync=fake:blob=game_udp:repeats=10:payload=all
