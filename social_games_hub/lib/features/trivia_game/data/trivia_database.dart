import '../models/trivia_question.dart';

class TriviaDatabase {
  static final List<TriviaQuestion> questions = [
    // General Knowledge (General Knowledge)
    TriviaQuestion(
      category: 'General Knowledge',
      text: 'ما هو أطول نهر في العالم؟',
      options: ['نهر النيل', 'نهر الأمازون', 'نهر المسيسيبي', 'نهر الدانوب'],
      correctIndex: 0,
    ),
    TriviaQuestion(
      category: 'General Knowledge',
      text: 'كم عدد قارات العالم؟',
      options: ['5', '6', '7', '8'],
      correctIndex: 2,
    ),
    TriviaQuestion(
      category: 'General Knowledge',
      text: 'أي كوكب يُعرف بالكوكب الأحمر؟',
      options: ['المشترى', 'المريخ', 'الزهرة', 'زحل'],
      correctIndex: 1,
    ),
    TriviaQuestion(
      category: 'General Knowledge',
      text: 'من هو مخترع المصباح الكهربائي؟',
      options: [
        'نيكولا تسلا',
        'ألبرت أينشتاين',
        'توماس إديسون',
        'ألكسندر جراهام بيل',
      ],
      correctIndex: 2,
    ),
    TriviaQuestion(
      category: 'General Knowledge',
      text: 'ما هي عاصمة اليابان؟',
      options: ['بكين', 'سيول', 'طوكيو', 'بانكوك'],
      correctIndex: 2,
    ),

    // Sports (Sports)
    TriviaQuestion(
      category: 'Sports',
      text: 'كم عدد اللاعبين في فريق كرة القدم؟',
      options: ['9', '10', '11', '12'],
      correctIndex: 2,
    ),
    TriviaQuestion(
      category: 'Sports',
      text: 'أين أقيمت أول دورة ألعاب أولمبية حديثة؟',
      options: ['لندن', 'شيكاغو', 'أثينا', 'باريس'],
      correctIndex: 2,
    ),
    TriviaQuestion(
      category: 'Sports',
      text: 'ما هي الرياضة التي تستخدم فيها الكرات الخشبية والمطارق؟',
      options: ['البولو', 'الكروكيه', 'الغولف', 'الهوكي'],
      correctIndex: 1,
    ),
    TriviaQuestion(
      category: 'Sports',
      text: 'من هو الهداف التاريخي لكأس العالم لكرة القدم؟',
      options: ['بيليه', 'مارادونا', 'ميروسلاف كلوزه', 'رونالدو البرازيلي'],
      correctIndex: 2,
    ),
    TriviaQuestion(
      category: 'Sports',
      text: 'ما هو طول شوط المباراة في كرة السلة للمحترفين (NBA)؟',
      options: ['10 دقائق', '12 دقيقة', '15 دقيقة', '20 دقيقة'],
      correctIndex: 1,
    ),

    // Medical (Medical)
    TriviaQuestion(
      category: 'Medical',
      text: 'ما هو العضو الذي يضخ الدم في الجسم؟',
      options: ['الكبد', 'الرئة', 'القلب', 'المعدة'],
      correctIndex: 2,
    ),
    TriviaQuestion(
      category: 'Medical',
      text: 'أين تقع أصغر عظمة في جسم الإنسان؟',
      options: ['الأنف', 'الأذن', 'العين', 'القدم'],
      correctIndex: 1,
    ),
    TriviaQuestion(
      category: 'Medical',
      text: 'ما هي فصيلة الدم التي تعرف بـ "المانح العام"؟',
      options: ['A', 'B', 'AB', 'O'],
      correctIndex: 3,
    ),
    TriviaQuestion(
      category: 'Medical',
      text: 'ما هو الفيتامين الذي يتم إنتاجه عند التعرض لأشعة الشمس؟',
      options: ['فيتامين أ', 'فيتامين ب', 'فيتامين ج', 'فيتامين د'],
      correctIndex: 3,
    ),
    TriviaQuestion(
      category: 'Medical',
      text: 'كم عدد أسنان البالغين الطبيعية؟',
      options: ['28', '30', '32', '34'],
      correctIndex: 2,
    ),

    // Cars (Cars)
    TriviaQuestion(
      category: 'Cars',
      text: 'ما هي الشركة التي تنتج سيارات "موستانج"؟',
      options: ['شيفروليه', 'فورد', 'دودج', 'تويوتا'],
      correctIndex: 1,
    ),
    TriviaQuestion(
      category: 'Cars',
      text: 'في أي دولة تأسست شركة "بي إم دبليو" (BMW)؟',
      options: ['الولايات المتحدة', 'إيطاليا', 'فرنسا', 'ألمانيا'],
      correctIndex: 3,
    ),
    TriviaQuestion(
      category: 'Cars',
      text: 'ماذا يعنى اختصار (ABS) في السيارات؟',
      options: [
        'نظام منع انغلاق المكابح',
        'نظام تعليق تلقائي',
        'نظام توازن متقدم',
        'نظام تثبيت السرعة',
      ],
      correctIndex: 0,
    ),
    TriviaQuestion(
      category: 'Cars',
      text: 'ما هي السيارة الأكثر مبيعاً في التاريخ؟',
      options: [
        'فورد موديل تي',
        'تويوتا كورولا',
        'فولكس فاجن بيتل',
        'هوندا سيفيك',
      ],
      correctIndex: 1,
    ),
    TriviaQuestion(
      category: 'Cars',
      text: 'من هو مؤسس شركة تيسلا موتورز؟',
      options: ['مارك زوكربيرج', 'إيلون ماسك', 'جيف بيزوس', 'بيل جيتس'],
      correctIndex: 1,
    ),

    // Religious (Religious)
    TriviaQuestion(
      category: 'Religious',
      text: 'كم عدد السور في القرآن الكريم؟',
      options: ['110', '112', '114', '116'],
      correctIndex: 2,
    ),
    TriviaQuestion(
      category: 'Religious',
      text: 'ما هي السورة التي تسمى بعروس القرآن؟',
      options: ['سورة البقرة', 'سورة الرحمن', 'سورة يس', 'سورة الكهف'],
      correctIndex: 1,
    ),
    TriviaQuestion(
      category: 'Religious',
      text: 'من هو النبي الذي ألقي في النار ولم تحرقه؟',
      options: [
        'إبراهيم عليه السلام',
        'موسى عليه السلام',
        'عيسى عليه السلام',
        'يوسف عليه السلام',
      ],
      correctIndex: 0,
    ),
    TriviaQuestion(
      category: 'Religious',
      text: 'من هو أول الخلفاء الراشدين؟',
      options: [
        'عمر بن الخطاب',
        'علي بن أبي طالب',
        'عثمان بن عفان',
        'أبو بكر الصديق',
      ],
      correctIndex: 3,
    ),
    TriviaQuestion(
      category: 'Religious',
      text: 'في أي شهر هجري نزل القرآن الكريم؟',
      options: ['رجب', 'شعبان', 'رمضان', 'شوال'],
      correctIndex: 2,
    ),

    // Culture (Culture)
    TriviaQuestion(
      category: 'Culture',
      text: 'من هو مؤلف رواية "البؤساء"؟',
      options: ['تشارلز ديكنز', 'فيكتور هوغو', 'وليام شكسبير', 'مارك توين'],
      correctIndex: 1,
    ),
    TriviaQuestion(
      category: 'Culture',
      text: 'أين تقع حدائق بابل المعلقة؟',
      options: ['مصر', 'سوريا', 'العراق', 'اليونان'],
      correctIndex: 2,
    ),
    TriviaQuestion(
      category: 'Culture',
      text: 'من رسم لوحة الموناليزا؟',
      options: [
        'بابلو بيكاسو',
        'فنسنت فان جوخ',
        'ليوناردو دا فينشي',
        'مايكل أنجلو',
      ],
      correctIndex: 2,
    ),
    TriviaQuestion(
      category: 'Culture',
      text: 'بأي لغة تتحدث دولة البرازيل؟',
      options: ['الإسبانية', 'البرتغالية', 'الإنجليزية', 'الفرنسية'],
      correctIndex: 1,
    ),
    TriviaQuestion(
      category: 'Culture',
      text: 'ما هو رمز السلام العالمي؟',
      options: ['النسر', 'الحمامة', 'الغزال', 'الأسد'],
      correctIndex: 1,
    ),
  ];
}
