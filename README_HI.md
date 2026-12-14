# Jeep Offroad 3D - Godot 4.3

यह एक शुरुआती 3D ऑफ-रोड ड्राइविंग प्रोटोटाइप है।

## Controls
- मोबाइल: ◀ / ▶ से मोड़ें, GO से तेज करें, BRAKE से धीमा करें, Ⅱ से Pause करें।
- PC: W/Up = accelerate, S/Down = brake, A/Left और D/Right = steering।

## GitHub से APK
1. ZIP Extract करें।
2. इसके अंदर की सभी फाइलें (छिपा हुआ `.github` folder भी) repository के root में upload करें।
3. पुराने `.github/workflows` workflow हटाएँ, केवल `android-apk.yml` रखें।
4. `main` branch में commit करें।
5. Actions में `Build Jeep Offroad 3D Android APK` चलाएँ।
6. सफल होने पर Artifacts से `Jeep-Offroad-3D-Android-APK` डाउनलोड करें।

ध्यान दें: यह starter prototype है, commercial-grade या physical Android device tested game नहीं। APK build की गारंटी नहीं है; Actions log में error आए तो उसे देखकर ठीक करना होगा।
