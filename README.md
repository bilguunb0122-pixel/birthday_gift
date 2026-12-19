# 🎁 Birthday Gift — Flutter + Django

An interactive birthday surprise (inspired by the video you sent, with a nicer design).
Someone creates a gift in the app → gets a short **code** → the birthday person enters the code and plays:

1. Pulsing heart → 2. "It's your birthday! Yay!!!" (confetti) → 3. "Happy Birthday, {name}" →
4. Light & blow out the cake candles → 5. Pop balloons to reveal reasons → 6. Polaroid photo carousel →
7. Typewriter handwritten letter → 8. Finale: confetti rain + teddy bear + "Made with love, {sender}"

Steps 5–7 are skipped automatically if no reasons / photos / letter were provided.

## Backend (Django)

```bash
cd backend
python3 -m venv venv && source venv/bin/activate      # Windows: venv\Scripts\activate
pip install -r requirements.txt
python manage.py migrate
python manage.py createsuperuser                       # optional, for /admin/
python manage.py runserver 0.0.0.0:8000
```

API
- `POST /api/gifts/`  (multipart): `recipient_name`, `sender_name`, `age?`, `letter?`, `reasons_json` (JSON list), `photos` (files, max 8)
- `GET  /api/gifts/<code>/`
- `GET  /api/health/`

Dev-only settings: `ALLOWED_HOSTS=['*']`, open CORS, local media storage. Lock these down before deploying.

## App (Flutter 3.19+)

```bash
cd app
./setup.sh        # runs `flutter create .`, `flutter pub get`, adds INTERNET / photo permissions
flutter run                                     # Android emulator (uses http://10.0.2.2:8000)
flutter run --dart-define=API_BASE=http://192.168.1.20:8000   # real phone: your PC's LAN IP
```

No backend yet? Tap **Watch demo** on the home screen — it works fully offline.
