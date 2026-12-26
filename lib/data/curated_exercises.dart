import '../models/exercise_model.dart';

/// Built-in curated gym exercise library with angles, grips, form cues,
/// Arabic names, common mistakes, and reliable open image URLs.
/// Works offline and fills in the details that public APIs often lack.
class CuratedExercises {
  static const List<String> muscleCategories = [
    'All',
    'Chest',
    'Back',
    'Shoulders',
    'Biceps',
    'Triceps',
    'Legs',
    'Abs',
  ];

  static String muscleLabelAr(String muscle) {
    switch (muscle.toLowerCase()) {
      case 'all':
        return 'الكل';
      case 'chest':
      case 'pectoralis major':
        return 'صدر';
      case 'back':
      case 'latissimus dorsi':
      case 'trapezius':
        return 'ظهر';
      case 'shoulders':
      case 'anterior deltoid':
      case 'deltoids':
        return 'كتف';
      case 'biceps':
      case 'biceps brachii':
        return 'باي';
      case 'triceps':
      case 'triceps brachii':
        return 'تراي';
      case 'legs':
      case 'quadriceps femoris':
      case 'gluteus maximus':
      case 'biceps femoris':
      case 'gastrocnemius':
      case 'calves':
        return 'رجل';
      case 'abs':
      case 'rectus abdominis':
      case 'obliques':
        return 'بطن';
      default:
        return muscle;
    }
  }

  static const List<ExerciseModel> all = [
    // ================= CHEST =================
    ExerciseModel(
      id: 9001,
      name: 'Flat Barbell Bench Press',
      arabicName: 'بنش برس بالبار مسطح (صدر وسط)',
      description:
          'The king of chest compound movements. Builds overall chest thickness, front delts, and triceps strength.',
      muscles: ['Chest', 'Triceps', 'Shoulders'],
      equipment: ['Barbell', 'Flat Bench'],
      imageUrl: 'https://wger.de/media/exercise-images/192/Bench-press-1.png',
      galleryImages: [
        'https://wger.de/media/exercise-images/192/Bench-press-1.png',
        'https://wger.de/media/exercise-images/192/Bench-press-2.png',
      ],
      benchAngle: '0° (مسطح - Flat)',
      grip: 'أعرض قليلاً من عرض الكتف (Wide-Medium)',
      targetPart: 'منتصف الصدر (Mid Pectoralis Major)',
      recommendedSetsReps: '4 × 6–10',
      difficulty: 'Intermediate',
      isCurated: true,
      formTips: [
        'ثبّت لوحي الكتف للخلف والأسفل (Retract Scapula) قبل ما ترفع البار.',
        'خلي كوعك بزاوية 45° مع جسمك مش 90° عشان تحمي مفصل الكتف.',
        'نزل البار لمنتصف الصدر (خط الحلمتين) بتحكم واطلع بقوة.',
        'ثبت رجليك كويس على الأرض واضغط بيها وقت الطلوع (Leg Drive).',
      ],
      commonMistakes: [
        'فتح الكوع 90° مما يسبب ضغط وإصابة في الكتف.',
        'ارتداد البار بسرعة على الصدر بدون تحكم.',
        'رفع المؤخرة عن الدكة أثناء الدفع.',
      ],
    ),
    ExerciseModel(
      id: 9002,
      name: 'Incline Dumbbell Press',
      arabicName: 'تجميع دمبل مائل عالي (صدر علوي)',
      description:
          'Targets the upper clavicular head of the chest for a fuller, shelf-like upper pec look.',
      muscles: ['Chest', 'Shoulders', 'Triceps'],
      equipment: ['Dumbbells', 'Incline Bench'],
      imageUrl: 'https://wger.de/media/exercise-images/16/Incline-press-1.png',
      galleryImages: [
        'https://wger.de/media/exercise-images/16/Incline-press-1.png',
      ],
      benchAngle: '30° – 45° (مائل عالي - الأفضل 30°)',
      grip: 'قبضة محايدة مائلة 45° (Neutral/Pronated)',
      targetPart: 'أعلى الصدر (Upper Chest)',
      recommendedSetsReps: '4 × 8–12',
      difficulty: 'Beginner',
      isCurated: true,
      formTips: [
        'زاوية 30° هي الأفضل؛ لو عليتها لـ 60° هيتحول لتمرين كتف أمامي.',
        'نزل الدمبلز لحد مستوى الصدر مع استطالة خفيفة في الكوع.',
        'اضغط لأعلى واجمع الدمبلز بدون ما تخبطهم في بعض.',
        'حافظ على صدرك مرفوع وكتفك مثبت في الدكة طول الحركة.',
      ],
      commonMistakes: [
        'رفع الدكة أكثر من اللازم فيشتغل الكتف بدل الصدر العلوي.',
        'عدم النزول لمدى حركي كامل.',
      ],
    ),
    ExerciseModel(
      id: 9003,
      name: 'Cable Chest Fly (High to Low)',
      arabicName: 'تفتيح كابل من أعلى لأسفل (صدر سفلي)',
      description:
          'Isolation movement providing constant tension across the entire range of motion to shape the lower and inner chest.',
      muscles: ['Chest'],
      equipment: ['Cable Machine'],
      imageUrl: 'https://wger.de/media/exercise-images/71/Cable-crossover-2.png',
      galleryImages: [
        'https://wger.de/media/exercise-images/71/Cable-crossover-2.png',
        'https://wger.de/media/exercise-images/122/Incline-cable-flyes-1.png',
      ],
      benchAngle: 'وقوف + ميل خفيف للأمام 15° (بكرة عالية)',
      grip: 'مقبض يد واحدة (D-Handle)',
      targetPart: 'أسفل وداخل الصدر (Lower & Inner Chest)',
      recommendedSetsReps: '3 × 12–15',
      difficulty: 'Beginner',
      isCurated: true,
      formTips: [
        'اضبط البكرة أعلى من مستوى الكتف وخذ خطوة للأمام.',
        'خلي في ثنية بسيطة وثابتة في الكوع طول التمرين.',
        'اضم يديك لأسفل أمام منتصف البطن واعصر الصدر ثانية.',
        'ارجع ببطء لحد ما تحس بشد كامل في الصدر.',
      ],
      commonMistakes: [
        'تحويل التمرين لدفع (Press) بدل ما يكون ضم (Fly).',
        'استخدام وزن ثقيل يخليك تهز ضهرك.',
      ],
    ),
    ExerciseModel(
      id: 9004,
      name: 'Decline Bench Press',
      arabicName: 'بنش برس مائل لأسفل (صدر سفلي)',
      description:
          'Emphasizes the lower fibers of the pectoralis major with reduced anterior deltoid involvement.',
      muscles: ['Chest', 'Triceps'],
      equipment: ['Barbell', 'Decline Bench'],
      imageUrl: 'https://wger.de/media/exercise-images/100/Decline-bench-press-1.png',
      benchAngle: '-15° إلى -30° (مائل لأسفل)',
      grip: 'متوسطة (أوسع من الكتف بشوية)',
      targetPart: 'أسفل الصدر (Lower Chest)',
      recommendedSetsReps: '3 × 8–12',
      difficulty: 'Intermediate',
      isCurated: true,
      formTips: [
        'ثبت رجليك كويس في مسند الدكة المائلة.',
        'نزل البار لأسفل الصدر تحت خط الحلمتين بتحكم.',
        'حافظ على كوعك مائل للداخل قليلاً بزاوية 45°.',
      ],
      commonMistakes: [
        'النزول بسرعة أو بدون مراقب (Spotter) عند الأوزان الثقيلة.',
      ],
    ),
    ExerciseModel(
      id: 9005,
      name: 'Chest Dips',
      arabicName: 'متوازي صدر (غطس)',
      description:
          'Bodyweight powerhouse for lower chest and triceps thickness when leaning slightly forward.',
      muscles: ['Chest', 'Triceps', 'Shoulders'],
      equipment: ['Dip Bars'],
      imageUrl: 'https://wger.de/media/exercise-images/194/34600351-8b0b-4cb0-8daa-583537be15b0.png',
      benchAngle: 'ميل الجذع للأمام 25°–30°',
      grip: 'قبضة متوازية (Parallel Grip)',
      targetPart: 'أسفل وجانب الصدر',
      recommendedSetsReps: '3 × 8–15',
      difficulty: 'Intermediate',
      isCurated: true,
      formTips: [
        'ميل صدرك للأمام وافتح كوعك للخارج شوية عشان التركيز يروح للصدر.',
        'انزل لحد ما كوعك يبقى 90° أو أعلى بشوية لو كتفك بيوجعك.',
        'لزيادة الصعوبة تقدر تعلق وزن في الحزام.',
      ],
      commonMistakes: [
        'الوقوف باستقامة تامة فيشتغل التراي أكثر من الصدر.',
        'النزول بعمق زائد يجهد مفصل الكتف.',
      ],
    ),

    // ================= BACK =================
    ExerciseModel(
      id: 9010,
      name: 'Lat Pulldown (Wide Grip)',
      arabicName: 'سحب أمامي عالي مسكة واسعة (مجنس)',
      description:
          'Builds back width by directly targeting the latissimus dorsi.',
      muscles: ['Back', 'Biceps'],
      equipment: ['Cable Machine', 'Lat Bar'],
      imageUrl: 'https://wger.de/media/exercise-images/158/0d51a0f2-622f-434b-beb8-1a003c54712a.png',
      galleryImages: [
        'https://wger.de/media/exercise-images/158/0d51a0f2-622f-434b-beb8-1a003c54712a.png',
      ],
      benchAngle: 'جلوس مع ميل خفيف للخلف 10°–15°',
      grip: 'مسكة واسعة (Wide Overhand Grip)',
      targetPart: 'عرض الظهر (Lats Width)',
      recommendedSetsReps: '4 × 10–12',
      difficulty: 'Beginner',
      isCurated: true,
      formTips: [
        'فكر إنك بتسحب بكوعك لتحت مش بإيديك.',
        'نزل البار لحد أعلى الصدر مع رفع الصدر لفوق.',
        'ارجع ببطء لحد ما تحس بشد كامل في المجنس.',
      ],
      commonMistakes: [
        'السحب خلف الرقبة (يسبب إصابات للكتف والرقبة).',
        'التأرجح للخلف بأوزان ثقيلة.',
      ],
    ),
    ExerciseModel(
      id: 9011,
      name: 'Barbell Bent-Over Row',
      arabicName: 'تجديف بالبار منحني (سمك الظهر)',
      description:
          'Essential compound exercise for building dense thickness across the entire back.',
      muscles: ['Back', 'Biceps'],
      equipment: ['Barbell'],
      imageUrl: 'https://wger.de/media/exercise-images/109/Barbell-rear-delt-row-1.png',
      benchAngle: 'ميل الجذع 45° مع ثبات الظهر مستقيم',
      grip: 'عادية أو معكوسة بعرض الكتف (Overhand/Underhand)',
      targetPart: 'سمك وسط الظهر والمجنس (Mid Back & Lats)',
      recommendedSetsReps: '4 × 8–10',
      difficulty: 'Intermediate',
      isCurated: true,
      formTips: [
        'حافظ على ضهرك مشدود ومستقيم تماماً زي اللوح.',
        'اسحب البار في اتجاه أسفل البطن أو السرة.',
        'اثبت ثانية فوق واعصر لوحي الكتف على بعض.',
      ],
      commonMistakes: [
        'تقويس أسفل الظهر (أخطر خطأ!).',
        'الوقوف بسرعة واستخدام قوة الدفع بدل الظهر.',
      ],
    ),
    ExerciseModel(
      id: 9012,
      name: 'Seated Cable Row',
      arabicName: 'سحب أرضي كابل (وسط الظهر)',
      description:
          'Controlled horizontal pull that builds mid-back density, rhomboids, and lower lats.',
      muscles: ['Back', 'Biceps'],
      equipment: ['Cable Machine', 'V-Bar'],
      imageUrl: 'https://wger.de/media/exercise-images/512/b938437e-ff00-4679-9036-acb41bb28bbd.png',
      benchAngle: 'جلوس مستقيم 90° (ميل خفيف للأمام في الشد)',
      grip: 'مسكة ضيقة محايدة (V-Handle)',
      targetPart: 'وسط الظهر وأسفل المجنس',
      recommendedSetsReps: '4 × 10–12',
      difficulty: 'Beginner',
      isCurated: true,
      formTips: [
        'افرد ظهرك واجعل صدرك عالي وقت السحب.',
        'اسحب المقبض لأسفل البطن مع ضم لوحي الكتف.',
        'ثبت كوعك قريب من جنبك طول الحركة.',
      ],
      commonMistakes: [
        'هز الضهر لقدام ولورا بقوة زي المجدف.',
      ],
    ),
    ExerciseModel(
      id: 9013,
      name: 'Single-Arm Dumbbell Row',
      arabicName: 'تجديف دمبل ذراع واحدة (منشار)',
      description:
          'Unilateral back movement that corrects strength imbalances and maximizes lat stretch.',
      muscles: ['Back', 'Biceps'],
      equipment: ['Dumbbell', 'Flat Bench'],
      imageUrl: 'https://wger.de/media/exercise-images/81/a751a438-ae2d-4751-8d61-cef0e9292174.png',
      benchAngle: 'جذع أفقي 0°–15°',
      grip: 'قبضة محايدة (Neutral Grip)',
      targetPart: 'المجنس السفلي وجانب الظهر (Lats)',
      recommendedSetsReps: '3 × 10–12 لكل ذراع',
      difficulty: 'Beginner',
      isCurated: true,
      formTips: [
        'اسحب الدمبل في قوس للخلف ناحية وسطك/الحوض مش لفوق عند الكتف.',
        'حافظ على عدم دوران ضهرك أثناء السحب.',
        'استخدم نفس عدد التكرارات للذراعين.',
      ],
      commonMistakes: [
        'رفع الدمبل للكتف فيشغل الترابيس والباي بدل المجنس.',
      ],
    ),

    // ================= SHOULDERS =================
    ExerciseModel(
      id: 9020,
      name: 'Overhead Dumbbell Shoulder Press',
      arabicName: 'ضغط كتف بالدمبل جالس',
      description:
          'Builds strong, capped anterior and lateral deltoids with better joint freedom than a fixed bar.',
      muscles: ['Shoulders', 'Triceps'],
      equipment: ['Dumbbells', 'Seated Bench'],
      imageUrl: 'https://wger.de/media/exercise-images/123/dumbbell-shoulder-press-large-1.png',
      benchAngle: '75° – 85° (مائل بسيط للخلف أفضل من 90°)',
      grip: 'قبضة أمامية مع ميل الكوع 30° للأمام',
      targetPart: 'الكتف الأمامي والجانبي',
      recommendedSetsReps: '4 × 8–12',
      difficulty: 'Beginner',
      isCurated: true,
      formTips: [
        'ضبط الكرسي على زاوية 75°–80° أريح بكتير للكتف وأسفل الظهر.',
        'ادخل كوعك للأمام قليلاً (Scapular Plane) بدل ما تفتحه 90° للجنب.',
        'اضغط لأعلى بدون قفل الكوع بالكامل في النهاية.',
      ],
      commonMistakes: [
        'تقويس أسفل الظهر بقوة لتعويض ثقل الوزن.',
      ],
    ),
    ExerciseModel(
      id: 9021,
      name: 'Dumbbell Lateral Raise',
      arabicName: 'رفرفة جانبي بالدمبل (كتف جانبي)',
      description:
          'The best isolation exercise to create broad, 3D shoulders.',
      muscles: ['Shoulders'],
      equipment: ['Dumbbells'],
      imageUrl: 'https://wger.de/media/exercise-images/148/lateral-dumbbell-raises-large-2.png',
      benchAngle: 'وقوف مع ميل خفيف للأمام 10°',
      grip: 'قبضة محايدة (الإبهام موازي للأرض أو مائل خفيف)',
      targetPart: 'الكتف الجانبي (Lateral Deltoid)',
      recommendedSetsReps: '4 × 12–20',
      difficulty: 'Beginner',
      isCurated: true,
      formTips: [
        'ارفع ذراعيك بزاوية 30° للأمام (مش للجنب تماماً).',
        'استخدم وزن متوسط أو خفيف عشان ما تستخدمش الترابيس.',
        'نزل الدمبل ببطء جداً لمدة 2–3 ثواني.',
      ],
      commonMistakes: [
        'هز الجسم أو رفع الكتفين لفوق (Shrugging).',
        'استخدام وزن تقيل جداً يقلل مدى الحركة.',
      ],
    ),
    ExerciseModel(
      id: 9022,
      name: 'Cable Face Pull',
      arabicName: 'فيس بول بالكابل (كتف خلفي)',
      description:
          'Fixes posture, strengthens rear delts, and keeps rotator cuffs healthy for heavy pressing.',
      muscles: ['Shoulders', 'Back'],
      equipment: ['Cable Machine', 'Rope'],
      imageUrl: 'https://wger.de/media/exercise-images/822/74affc0d-03b6-4f33-b5f4-a822a2615f68.png',
      benchAngle: 'وقوف مستقيم (البكرة في مستوى الوجه/الرأس)',
      grip: 'حبل بقبضة محايدة (Thumbs pointing back)',
      targetPart: 'الكتف الخلفي والكفة المدورة (Rear Delt)',
      recommendedSetsReps: '3 × 15–20',
      difficulty: 'Beginner',
      isCurated: true,
      formTips: [
        'اسحب الحبل ناحية جبهتك أو عينيك وافتح إيديك للخارج.',
        'اثبت ثانية في النهاية واعصر الكتف الخلفي.',
        'ركز على إن الكوع يبقى عالي ومفرود للجنب.',
      ],
      commonMistakes: [
        'السحب بالظهر أو استخدام وزن ثقيل يخليك تميل لورا.',
      ],
    ),

    // ================= BICEPS =================
    ExerciseModel(
      id: 9030,
      name: 'Barbell / EZ-Bar Biceps Curl',
      arabicName: 'مرجحة باي بالبار الزجزاج (EZ Bar)',
      description:
          'Classic mass builder for both heads of the biceps with wrist-friendly angles on the EZ bar.',
      muscles: ['Biceps'],
      equipment: ['EZ-Bar', 'Barbell'],
      imageUrl: 'https://wger.de/media/exercise-images/74/Bicep-curls-1.png',
      benchAngle: 'وقوف مستقيم',
      grip: 'بعرض الكتف (الزجزاج أريح للرسغ)',
      targetPart: 'رأس الباي الداخلي والخارجي',
      recommendedSetsReps: '3 × 8–12',
      difficulty: 'Beginner',
      isCurated: true,
      formTips: [
        'لزق كوعك في جنبك طول التمرين ولا تخليه يطلع لقدام.',
        'انزل لحد ما تفرد ذراعك تقريباً بالكامل عشان تأخذ استطالة كاملة.',
        'مفيش مرجحة بظهرك — ركز بالباي فقط.',
      ],
      commonMistakes: [
        'رفع الكوع للأمام فيشتغل الكتف الأمامي.',
        'هز الضهر لرفع وزن فوق طاقتك.',
      ],
    ),
    ExerciseModel(
      id: 9031,
      name: 'Incline Dumbbell Curl',
      arabicName: 'مرجحة باي بالدمبل على دكة مائلة',
      description:
          'Places the long head of the biceps under maximum stretch for peak development.',
      muscles: ['Biceps'],
      equipment: ['Dumbbells', 'Incline Bench'],
      imageUrl: 'https://wger.de/media/exercise-images/204/f1dbf953-4f0c-4a92-8927-a06b932489b1.webp',
      benchAngle: '45° – 60° (مائل للخلف)',
      grip: 'Supinated (راحة اليد للأمام/أعلى)',
      targetPart: 'الرأس الطويل للباي (Bicep Peak)',
      recommendedSetsReps: '3 × 10–12',
      difficulty: 'Intermediate',
      isCurated: true,
      formTips: [
        'سند ضهرك وراسك على الدكة وخلي كوعك ثابت ورا جسمك.',
        'ارفع الدمبل بلف الرسغ للخارج واعصر الباي ثانية.',
        'انزل ببطء كامل مع الحفاظ على ثبات الكتف.',
      ],
      commonMistakes: [
        'تقديم الكوع للأمام أثناء الرفع.',
      ],
    ),
    ExerciseModel(
      id: 9032,
      name: 'Hammer Curl',
      arabicName: 'هامر كيرل (شاكوش للباي والساعد)',
      description:
          'Targets the brachialis and brachioradialis to add arm thickness and forearm strength.',
      muscles: ['Biceps'],
      equipment: ['Dumbbells'],
      imageUrl: 'https://wger.de/media/exercise-images/86/Bicep-hammer-curl-1.png',
      benchAngle: 'وقوف مستقيم',
      grip: 'قبضة محايدة (Neutral / Hammer Grip)',
      targetPart: 'العضلة العضدية والساعد (Brachialis & Forearm)',
      recommendedSetsReps: '3 × 10–12',
      difficulty: 'Beginner',
      isCurated: true,
      formTips: [
        'خلي راحة اليد في مواجهة جسمك طول التمرين.',
        'ارفع الدمبل باتجاه الكتف ببطء وتحكم.',
      ],
      commonMistakes: [
        'الاستعجال في النزول وعدم التحكم في الوزن.',
      ],
    ),

    // ================= TRICEPS =================
    ExerciseModel(
      id: 9040,
      name: 'Cable Triceps Rope Pushdown',
      arabicName: 'تراي بالكابل بالحبل (سحب لأسفل)',
      description:
          'Great isolation move for the lateral head of the triceps with a huge contraction at the bottom.',
      muscles: ['Triceps'],
      equipment: ['Cable Machine', 'Rope'],
      imageUrl: 'https://wger.de/media/exercise-images/805/7a437824-e2cc-46e1-804a-674f0ea31d25.png',
      benchAngle: 'وقوف مع ميل خفيف للأمام 10°',
      grip: 'حبل بقبضة محايدة (مع فتح الحبل بالأسفل)',
      targetPart: 'الرأس الجانبي للتراي (Lateral Head)',
      recommendedSetsReps: '3 × 12–15',
      difficulty: 'Beginner',
      isCurated: true,
      formTips: [
        'ثبت كوعك بجانب جسمك تماماً زي المفصلة.',
        'لما توصل لتحت افتح طرفي الحبل لبره واعصر التراي ثانية.',
        'ارجع لفوق لحد زاوية 90° فقط عشان يفضل الشد مستمر.',
      ],
      commonMistakes: [
        'تحريك الكوع للأمام والخلف والضغط بوزن الجسم.',
      ],
    ),
    ExerciseModel(
      id: 9041,
      name: 'Overhead Cable Triceps Extension',
      arabicName: 'تراي خلف الرأس بالكابل (الرأس الطويل)',
      description:
          'Stretches and builds the long head of the triceps, which makes up the majority of arm size.',
      muscles: ['Triceps'],
      equipment: ['Cable Machine', 'Rope'],
      imageUrl: 'https://wger.de/media/exercise-images/659/a60452f1-e2ea-43fe-baa6-c1a2208d060c.png',
      benchAngle: 'وقوف مع خطوة للأمام وميل الجذع 20°',
      grip: 'حبل خلف الرأس',
      targetPart: 'الرأس الطويل للتراي (Long Head)',
      recommendedSetsReps: '3 × 10–14',
      difficulty: 'Intermediate',
      isCurated: true,
      formTips: [
        'خلي البكرة عند مستوى الحوض أو أسفل قليلاً لمدى حركة ممتاز.',
        'مد ذراعيك للأمام وأعلى مع تثبيت الكوع.',
        'تحكم في الرجوع لحد ما تحس بشد كامل خلف الذراع.',
      ],
      commonMistakes: [
        'فتح الكوعين للجنب بشكل مبالغ فيه.',
      ],
    ),

    // ================= LEGS =================
    ExerciseModel(
      id: 9050,
      name: 'Barbell Back Squat',
      arabicName: 'سكوات بالبار (تمرين الأرجل الأساسي)',
      description:
          'The king of lower body exercises. Builds quads, glutes, core stability, and overall strength.',
      muscles: ['Legs'],
      equipment: ['Barbell', 'Squat Rack'],
      imageUrl: 'https://wger.de/media/exercise-images/191/Front-squat-1-857x1024.png',
      galleryImages: [
        'https://wger.de/media/exercise-images/191/Front-squat-1-857x1024.png',
      ],
      benchAngle: 'قدمين بعرض الكتف مع فتح الأصابع 15°–30°',
      grip: 'أعرض قليلاً من الكتف مع تثبيت البار على الترابيس',
      targetPart: 'الأرجل الأمامية والمؤخرة (Quads & Glutes)',
      recommendedSetsReps: '4 × 6–10',
      difficulty: 'Intermediate',
      isCurated: true,
      formTips: [
        'خذ نفس عميق قبل النزول وشد بطنك (Bracing).',
        'انزل بحوضك للخلف ولأسفل لحد ما فخذك يوازي الأرض أو أقل.',
        'خلي ركبتيك ماشية في نفس اتجاه أصابع قدميك ولا تضمهم للداخل.',
      ],
      commonMistakes: [
        'دخول الركبة للداخل (Knee Cave) أثناء الطلوع.',
        'رفع الكعب عن الأرض (استخدم حذاء ثابت أو أسطوانات خفيفة تحت الكعب).',
      ],
    ),
    ExerciseModel(
      id: 9051,
      name: 'Leg Press',
      arabicName: 'دفع الأرجل بالجهاز (ليغ برس)',
      description:
          'Allows heavy, safe loading of the quadriceps and glutes with strong back support.',
      muscles: ['Legs'],
      equipment: ['Leg Press Machine'],
      imageUrl: 'https://wger.de/media/exercise-images/371/d2136f96-3a43-4d4c-9944-1919c4ca1ce1.webp',
      benchAngle: '45° (لو رجلك فوق يشغل المؤخرة/الخلفي، تحت يشغل الأمامي)',
      grip: 'أمسك مقابض الأمان الجانبية لثبات الحوض',
      targetPart: 'الأرجل الأمامية والمؤخرة',
      recommendedSetsReps: '4 × 10–12',
      difficulty: 'Beginner',
      isCurated: true,
      formTips: [
        'أهم قاعدة: لا تقفل ركبتيك بالكامل في أعلى الحركة!',
        'انزل لحد ما ركبتك توصل زاوية 90° بدون ما حوضك يترفع من الكرسي.',
        'تغيير مكان القدم بيغير الزاوية المستهدفة.',
      ],
      commonMistakes: [
        'قفل الركبة بالكامل مع الأوزان الثقيلة (خطر جداً!).',
        'رفع أسفل الظهر من الكرسي عند النزول.',
      ],
    ),
    ExerciseModel(
      id: 9052,
      name: 'Romanian Deadlift (RDL)',
      arabicName: 'ديدليفت روماني (الأرجل الخلفية)',
      description:
          'Best hip-hinge movement to stretch and build the hamstrings and glutes.',
      muscles: ['Legs', 'Back'],
      equipment: ['Barbell', 'Dumbbells'],
      imageUrl: 'https://wger.de/media/exercise-images/507/13d526ab-12fc-461e-828a-051dd7c13fb1.png',
      benchAngle: 'ثني الركبة 15° ثابتة + دفع الحوض للخلف',
      grip: 'قبضة بعرض الكتف (Overhand أو Straps)',
      targetPart: 'الأرجل الخلفية والمؤخرة (Hamstrings & Glutes)',
      recommendedSetsReps: '3 × 8–12',
      difficulty: 'Intermediate',
      isCurated: true,
      formTips: [
        'خلي البار قريب جداً من جسمك ورجليك طول الحركة.',
        'تخيل إنك بتقفل باب عربيه بمؤخرتك — ادفع الحوض للخلف.',
        'انزل لحد ما تحس بشد كامل في الخلفي (غالباً تحت الركبة بقليل).',
      ],
      commonMistakes: [
        'تقويس الظهر أو النزول أكثر من مرونة الخلفي.',
      ],
    ),
    ExerciseModel(
      id: 9053,
      name: 'Leg Extension',
      arabicName: 'رفرفة أمامي بالجهاز (تفصيلة الأمامي)',
      description:
          'Direct isolation exercise for sculpting and strengthening the quadriceps.',
      muscles: ['Legs'],
      equipment: ['Leg Extension Machine'],
      imageUrl: 'https://wger.de/media/exercise-images/369/3f31c84f-a6d9-4476-924e-c3766f006798.webp',
      benchAngle: 'جلوس 90° والركبة محاذية لمفصل الجهاز',
      grip: 'امسك المقابض الجانبية وثبت الحوض',
      targetPart: 'الفخذ الأمامي (Quadriceps)',
      recommendedSetsReps: '3 × 12–15',
      difficulty: 'Beginner',
      isCurated: true,
      formTips: [
        'اثبت ثانية في أعلى نقطة واعصر الفخذ الأمامي.',
        'انزل ببطء وتحكم بدون ما الوزن يخبط.',
      ],
      commonMistakes: [
        'رفع المؤخرة عن الكرسي أو سرعة الأداء.',
      ],
    ),

    // ================= ABS =================
    ExerciseModel(
      id: 9060,
      name: 'Cable Crunch',
      arabicName: 'بطن بالكابل (طحن بوزن)',
      description:
          'Allows progressive overload for the abs so your core grows stronger and more visible.',
      muscles: ['Abs'],
      equipment: ['Cable Machine', 'Rope'],
      imageUrl: 'https://wger.de/media/exercise-images/91/Crunches-1.png',
      benchAngle: 'ركوع على ركبتيك أمام الكابل',
      grip: 'حبل بجانب الرأس/الأذنين',
      targetPart: 'العضلات المستقيمة للبطن (Upper & Mid Abs)',
      recommendedSetsReps: '3 × 12–15',
      difficulty: 'Beginner',
      isCurated: true,
      formTips: [
        'ثبت حوضك ثابت تماماً ولا تقعد لورا.',
        'كور ضهرك واجمع قفصك الصدري ناحية الحوض.',
        'ركز على الزفير وقت النزول لعصر أقوى للبطن.',
      ],
      commonMistakes: [
        'السحب بالذراعين أو الجلوس بالحوض للخلف بدل ثني البطن.',
      ],
    ),
    ExerciseModel(
      id: 9061,
      name: 'Hanging Leg Raise',
      arabicName: 'رفع الأرجل على العقلة (بطن سفلي)',
      description:
          'Intense lower abs and core strength exercise.',
      muscles: ['Abs'],
      equipment: ['Pull-up Bar'],
      imageUrl: 'https://wger.de/media/exercise-images/979/27097a3a-5749-428d-b94c-6082afe390f6.png',
      benchAngle: 'تعلق مستقيم مع ثبات الكتف',
      grip: 'بعرض الكتف على العقلة',
      targetPart: 'أسفل البطن (Lower Abs)',
      recommendedSetsReps: '3 × 10–15',
      difficulty: 'Intermediate',
      isCurated: true,
      formTips: [
        'ارفع ركبتيك أو رجليك لفوق مع لف الحوض للأمام في آخر الحركة.',
        'انزل ببطء عشان تمنع المرجحة.',
      ],
      commonMistakes: [
        'المرجحة أو الاكتفاء برفع الفخذ فقط بدون لف الحوض.',
      ],
    ),
  ];

  static ExerciseModel? findByName(String name) {
    final lower = name.trim().toLowerCase();
    for (final ex in all) {
      if (ex.name.toLowerCase() == lower ||
          ex.arabicName.toLowerCase() == lower) {
        return ex;
      }
    }
    for (final ex in all) {
      if (ex.name.toLowerCase().contains(lower) ||
          lower.contains(ex.name.toLowerCase().split(' ').first)) {
        return ex;
      }
    }
    return null;
  }
}
