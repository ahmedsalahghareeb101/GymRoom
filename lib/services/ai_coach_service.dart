import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/nutrition_model.dart';

class AiCoachService {
  /// Optional user-supplied Gemini API key for live LLM answers.
  /// If empty, the smart built-in bilingual GymRoom AI Coach responds instantly offline.
  static String? geminiApiKey;

  Future<String> askCoach({
    required String question,
    NutritionProfile? nutritionProfile,
    String? roomName,
    String? userName,
  }) async {
    final key = geminiApiKey?.trim();
    if (key != null && key.isNotEmpty) {
      try {
        return await _askGemini(
          apiKey: key,
          question: question,
          nutritionProfile: nutritionProfile,
          roomName: roomName,
          userName: userName,
        );
      } catch (_) {
        // Fallback seamlessly to local coach if network/API key fails.
      }
    }

    await Future.delayed(const Duration(milliseconds: 450));
    return _localSmartReply(
      question,
      nutritionProfile: nutritionProfile,
      roomName: roomName,
      userName: userName,
    );
  }

  Future<String> _askGemini({
    required String apiKey,
    required String question,
    NutritionProfile? nutritionProfile,
    String? roomName,
    String? userName,
  }) async {
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=$apiKey',
    );

    final ctx = StringBuffer()
      ..writeln(
          'You are GymRoom AI Coach, a friendly expert personal trainer and nutritionist helping a squad of friends train together.')
      ..writeln(
          'Reply clearly in the same language the user writes (mostly Egyptian/Modern Arabic mixed with gym English terms). Keep answers practical, structured with bullet points, and encouraging.');

    if (userName != null && userName.isNotEmpty) {
      ctx.writeln('User name: $userName.');
    }
    if (roomName != null && roomName.isNotEmpty) {
      ctx.writeln('Squad room: $roomName.');
    }
    if (nutritionProfile != null) {
      ctx.writeln(
          'User Nutrition Profile: ${nutritionProfile.weightKg}kg, ${nutritionProfile.heightCm}cm, age ${nutritionProfile.age}, goal ${nutritionProfile.goal.labelEn}, target ${nutritionProfile.targetCalories} kcal, P:${nutritionProfile.proteinGrams}g C:${nutritionProfile.carbGrams}g F:${nutritionProfile.fatGrams}g.');
    }

    final response = await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'contents': [
              {
                'role': 'user',
                'parts': [
                  {'text': '${ctx.toString()}\n\nUser question: $question'}
                ],
              }
            ],
            'generationConfig': {
              'temperature': 0.7,
              'maxOutputTokens': 700,
            }
          }),
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception('Gemini API error ${response.statusCode}');
    }

    final data = jsonDecode(response.body);
    final text = data['candidates']?[0]?['content']?['parts']?[0]?['text'];
    if (text is String && text.trim().isNotEmpty) {
      return text.trim();
    }
    throw Exception('Empty Gemini response');
  }

  String _localSmartReply(
    String raw, {
    NutritionProfile? nutritionProfile,
    String? roomName,
    String? userName,
  }) {
    final q = raw.toLowerCase();
    final name = (userName != null && userName.isNotEmpty) ? 'يا $userName' : 'يا بطل';

    final p = nutritionProfile ?? const NutritionProfile();

    // 1. Bulk / Cut / Calories / Macros / Diet
    if (_matches(q, [
      'bulk',
      'cut',
      'تضخيم',
      'ضخامة',
      'تنشيف',
      'سعرات',
      'calorie',
      'macro',
      'دايت',
      'اكل',
      'أكل',
      'بروتين',
      'protein',
      'diet',
      'نظام غذائي',
      'نظام غزائي',
    ])) {
      final isCut = _matches(q, ['cut', 'تنشيف', 'خس', 'دهون', 'نزل']);
      final isBulk = _matches(q, ['bulk', 'تضخيم', 'ضخامة', 'زيادة', 'كبر']);

      if (isCut) {
        final cutCal = (p.tdee - 450).round().clamp(1200, 6000);
        final cutPro = (p.weightKg * 2.0).round();
        return '''أهلاً $name 💪 خطة **التنشيف (Cut)** المقترحة لوزنك الحالي (${p.weightKg.toStringAsFixed(0)} كجم):

🔥 **السعرات اليومية:** ~$cutCal سعرة (عجز 450 سعرة عن الثبات)
🥩 **البروتين:** $cutPro جم يومياً (مهم جداً عشان ما تخسرش عضل!)
💧 **المياه:** ${p.waterLiters.toStringAsFixed(1)} لتر يومياً

**أهم 4 نصائح للتنشيف:**
• حافظ على أوزانك الثقيلة في الجيم ومتقللهاش عشان الجسم يحافظ على العضلات.
• زود الخضار والجبنة القريش وصدور الفراخ والتونة للشبع.
• ابدأ بـ 8,000–10,000 خطوة يومياً أو 20 دقيقة كارديو بعد التمرين.
• افتح قسم **Nutrition & Calories** لحساب أرقامك الدقيقة وتسجيل وجباتك يومياً.''';
      }

      if (isBulk) {
        final bulkCal = (p.tdee + 300).round();
        final bulkPro = (p.weightKg * 1.8).round();
        return '''تمام $name 🔥 خطة **الضخامة النظيفة (Lean Bulk)** لوزنك (${p.weightKg.toStringAsFixed(0)} كجم):

📈 **السعرات اليومية:** ~$bulkCal سعرة (فائض 250–350 سعرة لبناء عضل بأقل دهون)
🥩 **البروتين:** $bulkPro جم يومياً
🍚 **الكارب:** ركّز عليه قبل وبعد التمرين (أرز، شوفان، بطاطا، موز).

**أفكار سناك عالية السعرات:**
• شوفان + لبن + موزة + زبدة فول سوداني (~520 سعرة).
• 2 توست + زبدة فول سوداني + كوب لبن (~450 سعرة).
• تابع زيادة وزنك: الهدف زيادة 0.25 – 0.5 كجم كل أسبوع.''';
      }

      return '''بناءً على بياناتك الحالية (${p.weightKg.toStringAsFixed(0)} كجم • الهدف: **${p.goal.labelAr}**):

🎯 **السعرات المطلوبة:** ${p.targetCalories} سعرة/يوم
🥩 **البروتين:** ${p.proteinGrams} جم
🍚 **الكارب:** ${p.carbGrams} جم
🥑 **الدهون:** ${p.fatGrams} جم
💧 **المياه:** ${p.waterLiters.toStringAsFixed(1)} لتر

اكتب لي **"خطة تنشيف"** أو **"خطة ضخامة"** أو عدّل طولك ووزنك من صفحة **Nutrition & Calories**!''';
    }

    // 2. Schedule / Split / Organization
    if (_matches(q, [
      'جدول',
      'split',
      'تنظيم',
      'ايام',
      'أيام',
      'schedule',
      'ppl',
      'upper',
      'push',
      'تمرين الاسبوع',
      'نظام تمرين',
      'شلة',
    ])) {
      return '''تنظيم الجروب هو سر الالتزام $name! إليك أفضل **3 جداول للشلة**:

1️⃣ **Push / Pull / Legs (PPL) — 6 أيام أو 3 أيام:**
• Push: صدر + كتف أمامي وجانبي + تراي
• Pull: ظهر + كتف خلفي + باي
• Legs: أرجل أمامية + خلفية + سمانة + بطن

2️⃣ **Upper / Lower — 4 أيام (الأفضل للمذاكرة والشغل):**
• سبت: Upper A | أحد: Lower A | تلات: Upper B | أربعاء: Lower B
• مثالي لإن كل عضلة بتتمرن مرتين في الأسبوع مع راحة كافية.

3️⃣ **Arnold Split — 6 أيام:**
• صدر وظهر | كتف وذراع | أرجل

💡 تقدر تضيف الجدول ده في **Create Workout Schedule** عشان كل أصحابك في ${roomName ?? 'الجروب'} يوافقوا عليه ويمشوا عليه سوا!''';
    }

    // 3. Chest angles
    if (_matches(q, ['صدر', 'chest', 'بنش', 'bench', 'incline', 'مائل', 'زاوية'])) {
      return '''أهم **زوايا الصدر** عشان صدرك يكبر كامل $name:

• **صدر علوي (Upper Chest):** دكة مائلة **30°** بالدمبل أو البار — لا تعليها لـ 60° عشان الكتف ما يسرقش التمرين.
• **صدر وسط (Mid Chest):** بنش برس مسطح **0°** — كوعك بزاوية **45°** مع جسمك (مش 90°).
• **صدر سفلي (Lower Chest):** كابل من أعلى لأسفل أو متوازي مع ميل جسمك للأمام **25°**.

💡 راجع صور وزوايا التمارين كلها من قسم **Exercise Library & Angles**!''';
    }

    // 4. Back / Shoulders / Legs / Arms
    if (_matches(q, ['ظهر', 'back', 'مجنس', 'lat', 'كتف', 'shoulder', 'رجل', 'leg', 'سكوات', 'squat', 'باي', 'تراي', 'arm'])) {
      return '''ملخص سريع للزوايا الذهبية $name:

• **الظهر:** لعرض المجنس اسحب **بكوعك لتحت** (Lat Pulldown)، وللسُمك اسحب **لأسفل البطن** (Cable Row / Barbell Row).
• **الكتف:** الرفرفة الجانبي ارفع ذراعك بزاوية **30° للأمام** بوزن متوسط بدون هز.
• **الأرجل:** في الليغ برس لا تقفل ركبتك أبداً، وفي الـ RDL ادفع حوضك للخلف مع ثبات ظهرك مستقيم.
• **الذراعين:** ثبّت كوعك بجانب جسمك تماماً في تمارين الباي والتراي.

افتح **Exercise Library** وشوف صورة كل تمرين والزاوية والأخطاء الشائعة!''';
    }

    // 5. Plateau / Stuck / Alternative machine
    if (_matches(q, ['وقف', 'ثابت', 'اوزان', 'أوزان', 'plateau', 'مش بزيد', 'بديل', 'مشغول', 'زحمة', 'جهاز', 'مفيش'])) {
      return '''لو **وقفت في الوزن** أو **الجهاز مشغول** $name، اعمل كده:

🔧 **لو الجهاز مشغول (بدائل فورية):**
• بنش برس مسطح ⇄ تجميع دمبل مسطح أو جهاز Chest Press
• بار سكوات ⇄ ليغ برس أو Bulgarian Split Squat
• Lat Pulldown ⇄ عقلة بمساعدة أو Pullover
• Cable Rope Pushdown ⇄ Dumbbell Overhead Extension

📈 **لو وزنك ثبت (كسر البلاتو):**
1. زود تكرارة واحدة أو 2.5 كجم فقط (Progressive Overload).
2. بطّأ النزول لـ 3 ثواني (Tempo) بدل ما تزود وزن.
3. تأكد إنك بتنام 7–8 ساعات وبتاكل بروتينك وكارب قبل التمرين.
4. اعمل أسبوع **Deload** بأوزان 60% لو بقالك أكتر من شهرين بتتمرن جامد.

ولا تنس تسجّل أوزانك في **My Weights & PRs** عشان تشوف تقدمك كل أسبوع!''';
    }

    // 6. Missed workout / Motivation / Rest / Supplements
    if (_matches(q, ['تعبان', 'كسل', 'فوت', 'غبت', 'راحة', 'sleep', 'نوم', 'كرياتين', 'creatine', 'مكمل'])) {
      return '''نصائح سريعة للاستشفاء والاستمرار $name:

• **لو فوتّ يوم تمرين:** كمل الجدول عادي من اليوم اللي بعده، مش لازم تمرن عضلتين ورا بعض وتجهد نفسك.
• **النوم:** أهم مكمل في العالم! أقل من 6 ساعات بيقلل البناء العضلي ويرفع الجوع.
• **الراحة بين المجموعات:** 2–3 دقايق للتمارين المركبة (سكوات/بنش)، و60–90 ثانية للعزل.
• **الكرياتين:** 5 جم يومياً مع شرب مياه كفاية (آمن جداً ومفيد للقوة).

اكتب للشلة في **Squad Chat** وحددوا ميعاد تمرين النهاردة سوا! 🔥''';
    }

    // Default helpful response
    return '''أهلاً $name! أنا **GymRoom AI Coach** 🤖💪

أقدر أساعدك أنت والشلة في أي حاجة تخص التمرين والتغذية:
• **زوايا التمرين:** اسألني مثلاً *"إيه زاوية الصدر العلوي؟"*
• **التنظيم والجدول:** *"اعملنا جدول PPL للشلة"*
• **التغذية والسعرات:** *"احسبلي سعرات التنشيف أو الضخامة"*
• **الأوزان والبدائل:** *"الجهاز مشغول، إيه البديل؟"* أو *"وزني ثابت في البنش"*

جرب تسألني سؤال محدد أو اختار من الاقتراحات السريعة تحت 👇''';
  }

  bool _matches(String text, List<String> keywords) {
    return keywords.any((k) => text.contains(k));
  }
}
