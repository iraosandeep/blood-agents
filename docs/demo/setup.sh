# Invents a set of agent sessions. The sessions are copies of `sleep`, so they can really be stopped.
set -e
H=/home/dev; F=/opt/fake; mkdir -p $F $H/.claude/sessions $H/.claude/projects $H/.codex/sessions $H/.local/share/opencode
for p in shop docs-site search mobile-app billing maps; do mkdir -p $H/code/$p; done
for a in claude codex opencode; do cp /bin/sleep $F/$a; done
NOW=$(date +%s); : > $F/table

# start AGENT FOLDER HOST_PID CPU MEMORY_KB AGE_SECONDS -> sets PID
start() {
  if [ "$1" = codex ]; then (cd $H/code/$2; exec $F/$1 9999 3<$H/.codex/sessions/rollout-x-01a1a6b3-0000-7000-8000-000000000001.jsonl) & else (cd $H/code/$2; exec $F/$1 9999) & fi
  PID=$!; echo "$PID $3 $((NOW - $6)) $4 $5 $1" >> $F/table
}
# claude NAME STATUS IDLE_SECONDS FOLDER HOST_PID CPU MEMORY_KB AGE INPUT_TOKENS OUTPUT_TOKENS
claude() {
  start claude "$4" $5 $6 $7 $8; id="00000000-0000-4000-8000-$(printf %012d $PID)"
  echo "{\"pid\":$PID,\"cwd\":\"$H/code/$4\",\"name\":\"$1\",\"status\":\"$2\",\"updatedAt\":$(((NOW - $3) * 1000)),\"sessionId\":\"$id\"}" > $H/.claude/sessions/$PID.json
  d=$H/.claude/projects/-home-dev-code-$4; mkdir -p $d
  cat > $d/$id.jsonl <<J
{"type":"user","message":{"content":"The tax on a \$19.99 order is off by one cent. Can you find out why?"}}
{"type":"assistant","message":{"id":"a","model":"claude-opus-5-6","content":[{"type":"text","text":"Found it. The tax is rounded for each item, then rounded again for the total. I will round once, at the end."}],"usage":{"input_tokens":0,"cache_read_input_tokens":$9,"output_tokens":${10}}}}
{"type":"user","message":{"content":"Good. Add a test for that order too."}}
{"type":"assistant","message":{"id":"b","model":"claude-opus-5-6","content":[{"type":"text","text":"Added a test with the \$19.99 order and two more that used to fail. All 48 tests pass."}],"usage":{"input_tokens":0,"output_tokens":0}}}
J
}
cat > $H/.codex/sessions/rollout-x-01a1a6b3-0000-7000-8000-000000000001.jsonl <<'J'
{"type":"event_msg","payload":{"type":"task_started"}}
{"type":"event_msg","payload":{"type":"token_count","info":{"total_token_usage":{"input_tokens":1840000,"output_tokens":21000}}}}
J
echo '{"id":"01a1a6b3-0000-7000-8000-000000000001","thread_name":"Speed up the search index"}' > $H/.codex/session_index.jsonl

claude "Fix checkout tax rounding" busy 0 shop 9001 6.2 412000 2520 18400000 96000; FIRST=$PID
claude "Write the release notes" waiting 40 docs-site 9002 0.4 238000 1500 2100000 14000
start codex search 9003 11.8 356000 1900
start opencode mobile-app 9003 0.3 298000 5400
claude "Migrate billing to Postgres 17" idle 11400 billing 9001 0.1 187000 21600 31200000 143000
claude "Explore map tile formats" idle 93600 maps 9002 0.0 164000 97200 9600000 38000
sqlite3 $H/.local/share/opencode/opencode.db "create table session_v2(id text,title text,directory text,parent_id text,time_archived integer,time_updated integer,time_busy integer,time_idle integer,cost real,tokens_input integer,tokens_output integer,tokens_reasoning integer,tokens_cache_read integer,tokens_cache_write integer);
insert into session_v2 values('ses_1','Add dark mode','$H/code/mobile-app',null,null,$(((NOW - 720) * 1000)),1,2,0.84,220000,18000,0,1900000,0);"

cat > $F/ps <<'P'
#!/bin/bash
now=$(date +%s)
{ echo "9001 1 $((now - 200000)) 1.2 410000 zed"; echo "9002 1 $((now - 200000)) 0.6 220000 iTerm2"; echo "9003 1 $((now - 200000)) 0.8 180000 ghostty"; cat /opt/fake/table; } |
while read -r pid parent start cpu mem name; do
  [ "$pid" -gt 9000 ] && [ "$pid" -lt 9004 ] || kill -0 "$pid" 2>/dev/null || continue
  case "$*" in *args=*) echo "$pid $name" ;; *) s=$((now - start)); printf '%d %d %d-%02d:%02d:%02d %s %d %s\n' $pid $parent $((s / 86400)) $((s % 86400 / 3600)) $((s % 3600 / 60)) $((s % 60)) $cpu $mem $name ;; esac
done
P
printf '#!/bin/sh\ncase "$*" in *api/ps*) echo '"'"'{"models":[{"name":"qwen3:8b","size":6012954214}]}'"'"' ;; esac\n' > $F/curl
printf '#!/bin/sh\ncat > /dev/null\n' > $F/wl-copy
printf '#!/bin/sh\nexit 0\n' > $F/notify-send
chmod +x $F/ps $F/curl $F/wl-copy $F/notify-send
