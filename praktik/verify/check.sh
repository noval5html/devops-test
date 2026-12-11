#!/usr/bin/env bash
# Penilai otomatis bagian praktik.
# Jalankan dari mana saja: bash praktik/verify/check.sh
# Semua PASS = tugas praktik selesai.

set -uo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
STARTER="$(cd "$HERE/../starter" 2>/dev/null && pwd)" || { echo "FAIL  folder praktik/starter tidak ditemukan"; exit 1; }
cd "$STARTER" || exit 1

APP_PORT="${APP_PORT:-8080}"
T1_PORT="${T1_PORT:-8081}"

pass=0
fail=0
ok() { echo "PASS  $1"; pass=$((pass + 1)); }
no() { echo "FAIL  $1"; fail=$((fail + 1)); }

cleanup() {
    docker rm -f praktik-t1 >/dev/null 2>&1
    docker compose down -v --remove-orphans >/dev/null 2>&1
}
trap cleanup EXIT

wait_http() { # wait_http <url> <harapan> <detik>
    local url="$1" want="$2" limit="${3:-25}" i body=""
    for i in $(seq 1 "$limit"); do
        body="$(curl -fsS -m 2 "$url" 2>/dev/null || true)"
        [ "$body" = "$want" ] && return 0
        sleep 1
    done
    return 1
}

echo "=============================================="
echo " TUGAS 1 — Dockerfile"
echo "=============================================="

if docker build -q -t devops-test-app ./app >/tmp/praktik-build.log 2>&1; then
    ok "image berhasil dibuild"
else
    no "image gagal dibuild"
    tail -15 /tmp/praktik-build.log
fi

docker rm -f praktik-t1 >/dev/null 2>&1
docker run -d --name praktik-t1 -p "$T1_PORT:8000" devops-test-app >/dev/null 2>&1
sleep 3
if [ "$(docker inspect -f '{{.State.Running}}' praktik-t1 2>/dev/null)" = "true" ]; then
    ok "container tetap berjalan"
else
    no "container langsung berhenti / gagal start"
    docker logs praktik-t1 2>&1 | tail -10
fi

if wait_http "http://localhost:$T1_PORT/health" "ok" 20; then
    ok "GET :$T1_PORT/health menjawab ok"
else
    no "GET :$T1_PORT/health tidak menjawab ok"
    docker logs praktik-t1 2>&1 | tail -10
fi

IMG_USER="$(docker inspect -f '{{.Config.User}}' devops-test-app 2>/dev/null || true)"
if [ -n "$IMG_USER" ] && [ "$IMG_USER" != "root" ] && [ "$IMG_USER" != "0" ] && [ "$IMG_USER" != "0:0" ]; then
    ok "image berjalan sebagai non-root ($IMG_USER)"
else
    no "image berjalan sebagai root / USER belum diset"
fi

IMG_HC="$(docker inspect -f '{{.Config.Healthcheck.Test}}' devops-test-app 2>/dev/null || true)"
if [ -n "$IMG_HC" ] && [ "$IMG_HC" != "<no value>" ]; then
    ok "image punya HEALTHCHECK"
else
    no "image belum punya HEALTHCHECK"
fi

docker rm -f praktik-t1 >/dev/null 2>&1

echo "=============================================="
echo " TUGAS 2 — Compose: aplikasi hidup + data bertahan"
echo "=============================================="

if docker compose up -d --build >/tmp/praktik-up.log 2>&1; then
    ok "docker compose up -d --build berhasil"
else
    no "docker compose up gagal"
    tail -20 /tmp/praktik-up.log
fi

if wait_http "http://localhost:$APP_PORT/health" "ok" 30; then
    ok "GET :$APP_PORT/health menjawab ok dari host"
else
    no "GET :$APP_PORT/health gagal dari host"
    docker compose logs app 2>&1 | tail -15
fi

N1="$(curl -fsS -m 3 "http://localhost:$APP_PORT/" 2>/dev/null || echo 0)"
N2="$(curl -fsS -m 3 "http://localhost:$APP_PORT/" 2>/dev/null || echo 0)"
case "$N1$N2" in
    ''|*[!0-9]*) no "respons / bukan angka (N1=$N1 N2=$N2)" ;;
    *)
        if [ "$N2" -gt "$N1" ]; then ok "counter naik tiap panggilan ($N1 -> $N2)"; else no "counter tidak naik ($N1 -> $N2)"; fi
        ;;
esac

docker compose down >/dev/null 2>&1          # sengaja TANPA -v: volume harus bertahan
docker compose up -d >/tmp/praktik-up2.log 2>&1
if wait_http "http://localhost:$APP_PORT/health" "ok" 30; then
    N3="$(curl -fsS -m 3 "http://localhost:$APP_PORT/" 2>/dev/null || echo 0)"
    case "$N3" in
        ''|*[!0-9]*) no "setelah down/up, respons / bukan angka ($N3)" ;;
        *)
            if [ "$N3" -gt "$N2" ]; then ok "data bertahan setelah down/up ($N2 -> $N3)"; else no "data hilang setelah down/up ($N2 -> $N3) — volume belum dipakai"; fi
            ;;
    esac
else
    no "aplikasi tidak naik lagi setelah down/up"
    tail -15 /tmp/praktik-up2.log
fi

echo "=============================================="
echo " TUGAS 3 — Database: siap dipakai, idempoten, tanpa password di file"
echo "=============================================="

docker compose down -v --remove-orphans >/dev/null 2>&1     # volume kosong: initdb lambat ikut teruji
if docker compose up -d db >/tmp/praktik-db.log 2>&1; then
    ok "service db bisa dinyalakan"
else
    no "service db gagal dinyalakan"
    tail -15 /tmp/praktik-db.log
fi

DB_C="$(docker compose ps -q db 2>/dev/null || true)"
DB_READY=0
for _i in $(seq 1 40); do
    _st="$(docker inspect -f '{{if .State.Health}}{{.State.Health.Status}}{{end}}' "$DB_C" 2>/dev/null || true)"
    if [ "$_st" = "healthy" ]; then DB_READY=1; break; fi
    sleep 1
done
if [ "$DB_READY" -eq 1 ]; then
    ok "service db punya HEALTHCHECK dan berstatus healthy"
else
    no "service db tidak pernah melaporkan healthy (healthcheck belum ada)"
fi

if docker compose run --rm -T migrate >/tmp/praktik-m1.log 2>&1; then
    ok "migrate sukses percobaan pertama (menunggu db siap)"
else
    no "migrate gagal percobaan pertama"
    tail -15 /tmp/praktik-m1.log
fi

if docker compose run --rm -T migrate >/tmp/praktik-m2.log 2>&1; then
    ok "migrate exit 0 saat dijalankan ulang"
else
    no "migrate gagal saat dijalankan ulang"
    tail -15 /tmp/praktik-m2.log
fi

ROWS="$(docker compose exec -T db sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -tAc "SELECT count(*) FROM hits;"' 2>/dev/null | tr -d '[:space:]')"
case "$ROWS" in
    ''|*[!0-9]*) no "tidak bisa membaca isi tabel hits (hasil: ${ROWS:-kosong})" ;;
    *)
        if [ "$ROWS" -eq 1 ]; then
            ok "migrate idempoten: tabel hits berisi 1 baris setelah 2x dijalankan"
        else
            no "migrate tidak idempoten: tabel hits berisi $ROWS baris setelah 2x dijalankan"
        fi
        ;;
esac

if grep -rqs "apppass123" docker-compose.yml db app 2>/dev/null; then
    no "password lama masih tertulis di docker-compose.yml / db / app"
else
    ok "tidak ada password tertulis di file yang di-commit"
fi

if grep -qs 'POSTGRES_PASSWORD' docker-compose.yml && grep -qs '\${POSTGRES_PASSWORD' docker-compose.yml; then
    ok "password dibaca dari variabel lingkungan"
else
    no "docker-compose.yml belum memakai \${POSTGRES_PASSWORD} / env_file"
fi

if [ -f .env ]; then
    ok "file .env ada (tidak ikut di-commit)"
else
    no "file .env tidak ada"
fi

if git check-ignore -q .env 2>/dev/null; then
    ok ".env tercantum di .gitignore"
else
    no ".env belum masuk .gitignore (atau repo belum di-init)"
fi

if [ -f NOTES.md ]; then
    ok "NOTES.md ada"
else
    echo "INFO  NOTES.md belum ada (bonus tidak dinilai otomatis — diperiksa manual)"
fi

SHOTS="$(ls ../bukti/*.png ../bukti/*.jpg 2>/dev/null | wc -l | tr -d '[:space:]')"
if [ "${SHOTS:-0}" -ge 3 ]; then
    ok "screenshot bukti ditemukan: $SHOTS file di praktik/bukti/"
else
    echo "INFO  screenshot bukti: ${SHOTS:-0} file di praktik/bukti/ (dianjurkan minimal 1 per tugas — dinilai manual)"
fi

echo "=============================================="
printf " HASIL: %d PASS, %d FAIL\n" "$pass" "$fail"
echo "=============================================="
[ "$fail" -eq 0 ] && echo "SEMUA PASS" || echo "MASIH ADA YANG GAGAL"
exit 0
