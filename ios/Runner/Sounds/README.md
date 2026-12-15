Notification sounds (`chime.wav`, `bell.wav`, `alarm.wav`, `adhan.wav`).
In Xcode, drag this folder into the Runner target ("Create folder references" off,
"Copy items if needed" on) so the files ship in the app bundle; iOS plays them by name.
iOS custom notification sounds must be shorter than 30 seconds.
