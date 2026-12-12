import 'package:flutter/material.dart';

void main() {
  runApp(const QuickSurveyApp());
}

/// 5분 퀵 설문 앱 메인 루트
class QuickSurveyApp extends StatelessWidget {
  const QuickSurveyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '5분 퀵 설문',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        fontFamily: 'Pretendard',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563EB),
          primary: const Color(0xFF2563EB),
          surface: Colors.white,
        ),
      ),
      builder: (context, child) {
        return Container(
          color: const Color(0xFFF1F5F9),
          child: child,
        );
      },
      home: const MainNavigationScreen(),
    );
  }
}

// ============================================================================
// [메인 내비게이션 루트] 3개 탭 하단 내비게이션 바 & 통합 모바일 프레임
// ============================================================================
class MainNavigationScreen extends StatefulWidget {
  final int initialIndex;

  const MainNavigationScreen({super.key, this.initialIndex = 0});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  late int _currentIndex;
  bool _isVerificationSubmitted = false;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _onTabSelected(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _handleScreenshotSubmitted() {
    setState(() {
      _isVerificationSubmitted = true;
    });
  }

  void _openRegistrationBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) => _SurveyRegistrationBottomSheet(
        onRegistered: () {
          setState(() {
            _currentIndex = 2; // 내 설문 현황 탭으로 즉시 전환
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Row(
                children: [
                  Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text('설문이 등록되었습니다! 내 설문 현황으로 이동합니다 (30P 차감)'),
                  ),
                ],
              ),
              backgroundColor: Color(0xFF2563EB),
              behavior: SnackBarBehavior.floating,
              duration: Duration(seconds: 3),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          body: IndexedStack(
            index: _currentIndex,
            children: [
              // 탭 0: 메인 홈 (설문 피드)
              SurveyHomeScreen(
                onNavigateToVerification: () => _onTabSelected(1),
                onOpenRegistration: () => _openRegistrationBottomSheet(context),
              ),
              // 탭 1: 응답 검증 및 승인
              VerificationScreen(
                isSubmitted: _isVerificationSubmitted,
                onSubmitScreenshot: _handleScreenshotSubmitted,
                onBackToHome: () => _onTabSelected(0),
              ),
              // 탭 2: 내 설문 현황
              MySurveyStatusScreen(
                onBackToHome: () => _onTabSelected(0),
              ),
            ],
          ),
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 메인 화면에서는 탭 바 바로 위에 '+ 내 설문 등록하기 (30P)' CTA 배치
              if (_currentIndex == 0)
                _BottomCtaBar(
                  onTap: () => _openRegistrationBottomSheet(context),
                ),
              // 3개 탭 하단 내비게이션 바
              _AppBottomNavigationBar(
                currentIndex: _currentIndex,
                onTap: _onTabSelected,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 공통 하단 내비게이션 바 컴포넌트
class _AppBottomNavigationBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _AppBottomNavigationBar({
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: Color(0xFFE2E8F0),
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 58,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                index: 0,
                label: '홈',
                icon: Icons.home_outlined,
                activeIcon: Icons.home_rounded,
              ),
              _buildNavItem(
                index: 1,
                label: '응답 검증',
                icon: Icons.verified_user_outlined,
                activeIcon: Icons.verified_user_rounded,
              ),
              _buildNavItem(
                index: 2,
                label: '내 설문',
                icon: Icons.pie_chart_outline_rounded,
                activeIcon: Icons.pie_chart_rounded,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required String label,
    required IconData icon,
    required IconData activeIcon,
  }) {
    final isSelected = currentIndex == index;
    final color = isSelected ? const Color(0xFF2563EB) : const Color(0xFF94A3B8);

    return Expanded(
      child: InkWell(
        onTap: () => onTap(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSelected ? activeIcon : icon,
              color: color,
              size: 22,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 데이터 모델 (Data Models)
// ============================================================================
class SurveyItem {
  final String department;
  final String estimatedTime;
  final String title;
  final int currentParticipants;
  final int targetParticipants;
  final int rewardPoint;
  final String? imageUrl;
  final String? imageCaption;
  final IconData? fallbackIcon;
  final Color? fallbackColor;
  final String? fallbackLabel;

  const SurveyItem({
    required this.department,
    required this.estimatedTime,
    required this.title,
    required this.currentParticipants,
    required this.targetParticipants,
    this.rewardPoint = 10,
    this.imageUrl,
    this.imageCaption,
    this.fallbackIcon,
    this.fallbackColor,
    this.fallbackLabel,
  });

  double get progressRate =>
      targetParticipants > 0 ? (currentParticipants / targetParticipants).clamp(0.0, 1.0) : 0.0;
}

class RespondentItem {
  final String idNumber;
  final String university;
  final String duration;
  final String qualityNote;
  final bool isApproved;

  const RespondentItem({
    required this.idNumber,
    required this.university,
    required this.duration,
    required this.qualityNote,
    required this.isApproved,
  });

  RespondentItem copyWith({
    String? idNumber,
    String? university,
    String? duration,
    String? qualityNote,
    bool? isApproved,
  }) {
    return RespondentItem(
      idNumber: idNumber ?? this.idNumber,
      university: university ?? this.university,
      duration: duration ?? this.duration,
      qualityNote: qualityNote ?? this.qualityNote,
      isApproved: isApproved ?? this.isApproved,
    );
  }
}

// ============================================================================
// [화면 1] 메인 홈 화면 (SurveyHomeScreen)
// ============================================================================
class SurveyHomeScreen extends StatelessWidget {
  final VoidCallback? onNavigateToVerification;
  final VoidCallback? onOpenRegistration;

  const SurveyHomeScreen({
    super.key,
    this.onNavigateToVerification,
    this.onOpenRegistration,
  });

  static const List<SurveyItem> dummySurveys = [
    SurveyItem(
      department: '컴퓨터소프트웨어과',
      estimatedTime: '약 3분',
      title: '전공생 AI 코딩 툴(Copilot, ChatGPT) 실태 및 만족도 조사',
      currentParticipants: 24,
      targetParticipants: 30,
      rewardPoint: 10,
      imageUrl:
          'https://images.unsplash.com/photo-1555066931-4365d14bab8c?w=600&auto=format&fit=crop&q=80',
      imageCaption: '첨부 이미지',
      fallbackIcon: Icons.code_rounded,
      fallbackColor: Color(0xFF2563EB),
      fallbackLabel: 'AI 코딩 툴 실태조사 관련 시안',
    ),
    SurveyItem(
      department: '미디어디자인학과',
      estimatedTime: '약 4분',
      title: '대학생 모바일 UI/UX 선호도 및 다크모드 사용성 조사',
      currentParticipants: 19,
      targetParticipants: 25,
      rewardPoint: 10,
      imageUrl:
          'https://images.unsplash.com/photo-1581291518857-4e27b48ff24e?w=600&auto=format&fit=crop&q=80',
      imageCaption: '설문 미리보기',
      fallbackIcon: Icons.palette_outlined,
      fallbackColor: Color(0xFF7C3AED),
      fallbackLabel: '모바일 UI/UX 다크모드 비교 시안',
    ),
    SurveyItem(
      department: '경영학부',
      estimatedTime: '약 2분',
      title: '개발자 협업 툴(Slack, Notion) 및 Git 사용 경험 조사',
      currentParticipants: 27,
      targetParticipants: 30,
      rewardPoint: 10,
      imageUrl: null, // 텍스트 전용 카드 예시
    ),
    SurveyItem(
      department: '간호·보건계열',
      estimatedTime: '약 5분',
      title: '시험 기간 대학생 수면 패턴 및 고카페인 음료 섭취 실태',
      currentParticipants: 12,
      targetParticipants: 30,
      rewardPoint: 10,
      imageUrl:
          'https://images.unsplash.com/photo-1517256064527-09c73fc73e38?w=600&auto=format&fit=crop&q=80',
      imageCaption: '첨부 이미지',
      fallbackIcon: Icons.local_cafe_outlined,
      fallbackColor: Color(0xFF059669),
      fallbackLabel: '수면 및 카페인 섭취량 체크표',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Column(
        children: [
          // 1. 상단 그라데이션 헤더 (@ac.kr 인증 및 설정 아이콘 팝업 연동)
          const _HeaderSection(),

          // 스크롤 가능한 메인 바디 영역
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 2. 포인트 진행률 배너 카드
                  const _PointProgressBanner(),

                  const SizedBox(height: 24),

                  // 3. '지금 참여 가능한 설문' 섹션 헤더
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Text(
                            '지금 참여 가능한 설문',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F172A),
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              '4',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF2563EB),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Row(
                        children: [
                          Icon(Icons.tune_rounded, size: 16, color: Color(0xFF64748B)),
                          SizedBox(width: 4),
                          Text(
                            '최신순',
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF64748B),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // 설문 카드 리스트 (탭 시 두 번째 화면으로 이동)
                  ...dummySurveys.map(
                    (survey) => _SurveyCard(
                      survey: survey,
                      onTap: () {
                        if (onNavigateToVerification != null) {
                          onNavigateToVerification!();
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const VerificationScreen(),
                            ),
                          );
                        }
                      },
                    ),
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 1. 메인 홈 상단 헤더 섹션 (학교 인증 팝업 & 앱 설정 바텀시트 연동)
class _HeaderSection extends StatelessWidget {
  const _HeaderSection();

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: topPadding + 12,
        left: 20,
        right: 20,
        bottom: 24,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1D4ED8),
            Color(0xFF2563EB),
            Color(0xFF3B82F6),
          ],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x261D4ED8),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // '@ac.kr 인증' 뱃지 (탭 시 웹메일 인증 상세 모달 다이얼로그)
              InkWell(
                onTap: () => _showStudentVerificationDialog(context),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified_rounded,
                        color: Colors.white,
                        size: 14,
                      ),
                      SizedBox(width: 5),
                      Text(
                        '@ac.kr 인증',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              // 보유 포인트 뱃지
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.monetization_on_rounded,
                      color: Color(0xFFF59E0B),
                      size: 16,
                    ),
                    SizedBox(width: 4),
                    Text(
                      '보유 20 P',
                      style: TextStyle(
                        color: Color(0xFF1E293B),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // 설정(톱니바퀴) 아이콘 (탭 시 앱 설정 바텀시트 열림)
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.settings_outlined, color: Colors.white, size: 20),
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.all(6),
                  constraints: const BoxConstraints(),
                  onPressed: () => _showSettingsBottomSheet(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            '5분 퀵 설문',
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '캠퍼스 학우들과 빠르게 주고받는 대학생 맞춤 설문',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 13,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

/// 2. 메인 홈 포인트 진행률 배너 카드
class _PointProgressBanner extends StatelessWidget {
  const _PointProgressBanner();

  @override
  Widget build(BuildContext context) {
    const currentPoints = 20;
    const targetPoints = 30;
    const progress = currentPoints / targetPoints;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFEFF6FF),
            Color(0xFFDBEAFE),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFBFDBFE),
          width: 1.2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x141E40AF),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF2563EB),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '내 설문 등록까지 단 1회 남음!',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1E3A8A),
                        letterSpacing: -0.3,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      '3회 참여(30P) = 내 설문 1개',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF2563EB),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  '67%',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF2563EB),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: const LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Color(0xFFBFDBFE),
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2563EB)),
            ),
          ),
          const SizedBox(height: 8),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '현재 2회 응답 완료 (20P)',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF475569),
                ),
              ),
              Text(
                '목표 30P (3회)',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 3. 개별 설문 카드 컴포넌트 (좌우 Row 구조 & 72x72 통일 썸네일 규격)
class _SurveyCard extends StatelessWidget {
  final SurveyItem survey;
  final VoidCallback onTap;

  const _SurveyCard({
    required this.survey,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x080F172A),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 좌측 본문 영역: [학과/소요시간 태그 & 포인트 -> 설문 제목(최대 2줄) -> 모집 인원/게이지 바]
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. 학과/시간 태그 & 보상 포인트 뱃지
                      Row(
                        children: [
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.school_outlined,
                                    size: 11,
                                    color: Color(0xFF475569),
                                  ),
                                  const SizedBox(width: 3),
                                  Flexible(
                                    child: Text(
                                      '${survey.department} · ${survey.estimatedTime}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF475569),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 5),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF3C7),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: const Color(0xFFFDE68A),
                                width: 0.8,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.add_circle_outline_rounded,
                                  size: 11,
                                  color: Color(0xFFD97706),
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  '+${survey.rewardPoint} P',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFFB45309),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      // 2. 설문 제목 (최대 2줄)
                      Text(
                        survey.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                          height: 1.35,
                          letterSpacing: -0.2,
                        ),
                      ),

                      const SizedBox(height: 10),

                      // 3. 모집 인원 / 게이지 바 (메인 테마 블루 계열 통일)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '모집 ${survey.currentParticipants} / ${survey.targetParticipants}명',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF64748B),
                            ),
                          ),
                          Text(
                            '${(survey.progressRate * 100).toInt()}%',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF2563EB),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(
                          value: survey.progressRate,
                          minHeight: 4,
                          backgroundColor: const Color(0xFFEFF6FF),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFF2563EB),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),

                // 우측 끝: 72x72 통일 정사각형 둥근 썸네일
                _SurveyCardThumbnail(survey: survey),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 개별 설문 카드 우측 72x72 통일 썸네일 (BorderRadius.circular(10))
class _SurveyCardThumbnail extends StatelessWidget {
  final SurveyItem survey;

  const _SurveyCardThumbnail({required this.survey});

  @override
  Widget build(BuildContext context) {
    if (survey.imageUrl != null) {
      return Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: const Color(0xFFE2E8F0),
            width: 0.8,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                survey.imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => _buildFallbackGraphic(),
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return _buildFallbackGraphic();
                },
              ),
              if (survey.imageCaption != null)
                Positioned(
                  bottom: 3,
                  left: 3,
                  right: 3,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1.5),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      survey.imageCaption!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    // 사진이 없는 게시글도 높이가 들쭉날쭉하지 않도록 동일한 72x72 크기의 깔끔한 기본 아이콘 박스
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFDBEAFE),
          width: 1,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              survey.fallbackIcon ?? Icons.assignment_outlined,
              size: 26,
              color: survey.fallbackColor ?? const Color(0xFF2563EB),
            ),
            const SizedBox(height: 2),
            Text(
              '설문',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: survey.fallbackColor ?? const Color(0xFF2563EB),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFallbackGraphic() {
    return Container(
      color: const Color(0xFFEFF6FF),
      child: Center(
        child: Icon(
          survey.fallbackIcon ?? Icons.image_outlined,
          size: 26,
          color: survey.fallbackColor ?? const Color(0xFF2563EB),
        ),
      ),
    );
  }
}

/// 4. 메인 홈 하단 고정 CTA 버튼 바
class _BottomCtaBar extends StatelessWidget {
  final VoidCallback onTap;

  const _BottomCtaBar({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2563EB),
            foregroundColor: Colors.white,
            elevation: 2,
            shadowColor: const Color(0x662563EB),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '+ 내 설문 등록하기 (30P)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// [화면 2] 응답 검증 및 승인 화면 (VerificationScreen)
// ============================================================================
class VerificationScreen extends StatefulWidget {
  final VoidCallback? onBackToHome;
  final bool isSubmitted;
  final VoidCallback? onSubmitScreenshot;

  const VerificationScreen({
    super.key,
    this.onBackToHome,
    this.isSubmitted = false,
    this.onSubmitScreenshot,
  });

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  late bool _localSubmitted;

  @override
  void initState() {
    super.initState();
    _localSubmitted = widget.isSubmitted;
  }

  @override
  void didUpdateWidget(covariant VerificationScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isSubmitted != widget.isSubmitted) {
      _localSubmitted = widget.isSubmitted;
    }
  }

  void _handleSubmit() {
    setState(() {
      _localSubmitted = true;
    });
    if (widget.onSubmitScreenshot != null) {
      widget.onSubmitScreenshot!();
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
            SizedBox(width: 8),
            Expanded(
              child: Text('검수 요청이 접수되었습니다. (보통 30분 이내 승인)'),
            ),
          ],
        ),
        backgroundColor: Color(0xFFBE123C),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bodyContent = SafeArea(
      top: false,
      child: Column(
        children: [
          // 1. 상단 크림슨/레드 그라데이션 헤더
          _VerificationHeader(onBackToHome: widget.onBackToHome),

          // 스크롤 가능한 본문 영역
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 2. 포인트 지급 대기 배너 카드
                  const _PendingPointBanner(),

                  const SizedBox(height: 24),

                  // 섹션 헤더
                  const Row(
                    children: [
                      Text(
                        '검증 절차 안내',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                          letterSpacing: -0.3,
                        ),
                      ),
                      SizedBox(width: 8),
                      Text(
                        '3단계 순차 진행',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // 3. 3단계 검증 프로세스 카드 리스트 (제출 상태 실시간 반영)
                  _VerificationStepsSection(isSubmitted: _localSubmitted),

                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    // 단독 라우트로 PUSH된 경우 Scaffold로 감싸서 반환
    if (Navigator.canPop(context)) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Scaffold(
            backgroundColor: const Color(0xFFF8FAFC),
            body: bodyContent,
            bottomNavigationBar: _VerificationBottomCta(
              isSubmitted: _localSubmitted,
              onTap: _handleSubmit,
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        Expanded(child: bodyContent),
        _VerificationBottomCta(
          isSubmitted: _localSubmitted,
          onTap: _handleSubmit,
        ),
      ],
    );
  }
}

/// 2-1. 검증 화면 상단 헤더
class _VerificationHeader extends StatelessWidget {
  final VoidCallback? onBackToHome;

  const _VerificationHeader({this.onBackToHome});

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: topPadding + 8,
        left: 12,
        right: 20,
        bottom: 24,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF9F1239),
            Color(0xFFBE123C),
            Color(0xFFE11D48),
          ],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x33BE123C),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                onPressed: () {
                  if (Navigator.canPop(context)) {
                    Navigator.of(context).pop();
                  } else if (onBackToHome != null) {
                    onBackToHome!();
                  }
                },
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.shield_rounded,
                      color: Colors.white,
                      size: 15,
                    ),
                    SizedBox(width: 4),
                    Text(
                      '무임승차 차단',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '응답 검증 및 승인',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '정직하고 성실한 응답자에게 포인트가 정상 정산됩니다',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 2-2. 포인트 지급 대기 배너 카드
class _PendingPointBanner extends StatelessWidget {
  const _PendingPointBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFF1F2),
            Color(0xFFFFE4E6),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFFECDD3),
          width: 1.2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14BE123C),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFFFE4E6),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFFFDA4AF),
                width: 1,
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 14,
                  color: Color(0xFFBE123C),
                ),
                SizedBox(width: 4),
                Text(
                  '즉시 지급 X · 성실 응답 검증 후 지급',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFBE123C),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Color(0xFFE11D48),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.hourglass_top_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                '지급 대기 10 P',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF881337),
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: const Color(0xFFD1FAE5),
                width: 1,
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFF10B981),
                  size: 16,
                ),
                SizedBox(width: 6),
                Text(
                  '최소 응답 시간 02분 45초 충족 완료',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF065F46),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 2-3. 3단계 검증 프로세스 카드 리스트
class _VerificationStepsSection extends StatelessWidget {
  final bool isSubmitted;

  const _VerificationStepsSection({this.isSubmitted = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const _StepCard(
          stepNumber: 1,
          themeColor: Color(0xFF10B981),
          lightBgColor: Color(0xFFECFDF5),
          badgeText: '측정 완료',
          statusIcon: Icons.check_circle_rounded,
          title: '1단계 · 응답 시간 자동 측정',
          description: '1분 미만 1초 찍기 응답 자동 반려',
          extraDetail: '측정 기록: 02분 45초 (기준 1분 00초 초과 달성)',
        ),
        const SizedBox(height: 12),
        _StepCard(
          stepNumber: 2,
          themeColor: isSubmitted ? const Color(0xFF10B981) : const Color(0xFF2563EB),
          lightBgColor: isSubmitted ? const Color(0xFFECFDF5) : const Color(0xFFEFF6FF),
          badgeText: isSubmitted ? '인증 완료' : '인증 진행',
          statusIcon: isSubmitted ? Icons.check_circle_rounded : Icons.add_photo_alternate_rounded,
          title: '2단계 · 제출 완료 화면 인증',
          description: isSubmitted
              ? '구글 폼 제출 완료 스크린샷 첨부 완료 (submission_screen.png)'
              : '구글 폼 제출 완료 스크린샷 첨부',
          extraDetail: isSubmitted
              ? '검수 요청이 접수되어 출제자가 확인 중입니다'
              : '아래 버튼을 눌러 제출 확인 화면을 업로드해 주세요',
        ),
        const SizedBox(height: 12),
        _StepCard(
          stepNumber: 3,
          themeColor: const Color(0xFFE11D48),
          lightBgColor: const Color(0xFFFFF1F2),
          badgeText: isSubmitted ? '검수 진행 중' : '대기 중',
          statusIcon: Icons.fact_check_outlined,
          title: '3단계 · 출제자 데이터 검수 승인',
          description: '이상 없을 시 대기 포인트 정산 완료',
          extraDetail: isSubmitted
              ? '스크린샷 접수 완료. 보통 30분 이내 승인 처리됩니다'
              : '스크린샷 제출 후 보통 30분 이내 승인 처리됩니다',
        ),
      ],
    );
  }
}

/// 개별 단계 카드 위젯
class _StepCard extends StatelessWidget {
  final int stepNumber;
  final Color themeColor;
  final Color lightBgColor;
  final String badgeText;
  final IconData statusIcon;
  final String title;
  final String description;
  final String extraDetail;

  const _StepCard({
    required this.stepNumber,
    required this.themeColor,
    required this.lightBgColor,
    required this.badgeText,
    required this.statusIcon,
    required this.title,
    required this.description,
    required this.extraDetail,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x080F172A),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 5,
              decoration: BoxDecoration(
                color: themeColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: lightBgColor,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(statusIcon, color: themeColor, size: 16),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF0F172A),
                                    letterSpacing: -0.2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: lightBgColor,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: themeColor.withValues(alpha: 0.3),
                              width: 0.8,
                            ),
                          ),
                          child: Text(
                            badgeText,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: themeColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF334155),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      extraDetail,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF64748B),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 2-4. 검증 화면 하단 고정 CTA 버튼
class _VerificationBottomCta extends StatelessWidget {
  final VoidCallback onTap;
  final bool isSubmitted;

  const _VerificationBottomCta({
    required this.onTap,
    this.isSubmitted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: isSubmitted ? const Color(0xFF059669) : const Color(0xFFE11D48),
            foregroundColor: Colors.white,
            elevation: 3,
            shadowColor: const Color(0x66E11D48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isSubmitted ? Icons.check_circle_rounded : Icons.file_upload_outlined,
                size: 20,
                color: Colors.white,
              ),
              const SizedBox(width: 6),
              Text(
                isSubmitted ? '스크린샷 접수 완료됨 (승인 대기)' : '완료 스크린샷 제출하기',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// [화면 3] 내 설문 현황 화면 (MySurveyStatusScreen)
// ============================================================================
class MySurveyStatusScreen extends StatefulWidget {
  final VoidCallback? onBackToHome;

  const MySurveyStatusScreen({super.key, this.onBackToHome});

  @override
  State<MySurveyStatusScreen> createState() => _MySurveyStatusScreenState();
}

class _MySurveyStatusScreenState extends State<MySurveyStatusScreen> {
  late List<RespondentItem> _respondents;

  @override
  void initState() {
    super.initState();
    _respondents = [
      const RespondentItem(
        idNumber: '27',
        university: '연세대',
        duration: '3분 12초',
        qualityNote: '성실 응답',
        isApproved: true,
      ),
      const RespondentItem(
        idNumber: '28',
        university: '고려대',
        duration: '2분 50초',
        qualityNote: '검수 대기',
        isApproved: false,
      ),
      const RespondentItem(
        idNumber: '26',
        university: '성균관대',
        duration: '4분 05초',
        qualityNote: '성실 응답',
        isApproved: true,
      ),
      const RespondentItem(
        idNumber: '25',
        university: '한양대',
        duration: '3분 40초',
        qualityNote: '성실 응답',
        isApproved: true,
      ),
    ];
  }

  void _approveRespondent(int index) {
    if (_respondents[index].isApproved) return;

    setState(() {
      _respondents[index] = _respondents[index].copyWith(
        isApproved: true,
        qualityNote: '성실 응답 (승인 완료)',
      );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('응답자 #${_respondents[index].idNumber} 님의 포인트(10P) 승인이 완료되었습니다!'),
        backgroundColor: const Color(0xFF059669),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bodyContent = SafeArea(
      top: false,
      child: Column(
        children: [
          // 1. 상단 에메랄드/그린 그라데이션 헤더
          _MySurveyHeader(onBackToHome: widget.onBackToHome),

          // 스크롤 가능한 본문 영역
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 2. 설문 달성률 요약 배너 카드
                  const _AchievementBanner(),

                  const SizedBox(height: 24),

                  // 섹션 타이틀
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          '응답 데이터 확인 및 포인트 승인',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0F172A),
                            letterSpacing: -0.3,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          '27건 완료',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF059669),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // 3. 응답자 리스트 (로컬 상태 연동)
                  ..._respondents.asMap().entries.map(
                        (entry) => _RespondentCard(
                          item: entry.value,
                          onApprove: () => _approveRespondent(entry.key),
                        ),
                      ),

                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    if (Navigator.canPop(context)) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Scaffold(
            backgroundColor: const Color(0xFFF8FAFC),
            body: bodyContent,
            bottomNavigationBar: const _MySurveyBottomCta(),
          ),
        ),
      );
    }

    return Column(
      children: [
        Expanded(child: bodyContent),
        const _MySurveyBottomCta(),
      ],
    );
  }
}

/// 3-1. 내 설문 현황 상단 헤더
class _MySurveyHeader extends StatelessWidget {
  final VoidCallback? onBackToHome;

  const _MySurveyHeader({this.onBackToHome});

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: topPadding + 8,
        left: 12,
        right: 20,
        bottom: 24,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF047857),
            Color(0xFF059669),
            Color(0xFF10B981),
          ],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x33059669),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                onPressed: () {
                  if (Navigator.canPop(context)) {
                    Navigator.of(context).pop();
                  } else if (onBackToHome != null) {
                    onBackToHome!();
                  }
                },
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.pie_chart_rounded,
                      color: Colors.white,
                      size: 15,
                    ),
                    SizedBox(width: 4),
                    Text(
                      '0원 목표 달성',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '내 설문 현황',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '포인트 품앗이로 사비 없이 완성하는 대학생 리서치',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 3-2. 설문 달성률 요약 배너 카드
class _AchievementBanner extends StatelessWidget {
  const _AchievementBanner();

  @override
  Widget build(BuildContext context) {
    const completedCount = 27;
    const targetCount = 30;
    const rate = completedCount / targetCount;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFECFDF5),
            Color(0xFFD1FAE5),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFA7F3D0),
          width: 1.2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14059669),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFD1FAE5),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFF6EE7B7),
                    width: 1,
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.savings_outlined,
                      size: 14,
                      color: Color(0xFF047857),
                    ),
                    SizedBox(width: 4),
                    Text(
                      '사비 지출 0원 · 목표 30명 수집',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF047857),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF059669),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  '90%',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              const Text(
                '27 / 30명',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF064E3B),
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF059669),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  '완료',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: const LinearProgressIndicator(
              value: rate,
              minHeight: 10,
              backgroundColor: Color(0xFFA7F3D0),
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF059669)),
            ),
          ),
          const SizedBox(height: 12),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.schedule_rounded,
                    size: 13,
                    color: Color(0xFF047857),
                  ),
                  SizedBox(width: 4),
                  Text(
                    '등록 9시간 경과',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF065F46),
                    ),
                  ),
                ],
              ),
              Text(
                '달성률 90% (마감 임박)',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF047857),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 3-3. 응답자 개별 카드 위젯 (승인 인터랙션 지원)
class _RespondentCard extends StatelessWidget {
  final RespondentItem item;
  final VoidCallback onApprove;

  const _RespondentCard({
    required this.item,
    required this.onApprove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x080F172A),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: item.isApproved
                        ? const Color(0xFFECFDF5)
                        : const Color(0xFFFEF3C7),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    item.isApproved
                        ? Icons.check_circle_outline_rounded
                        : Icons.pending_actions_rounded,
                    color: item.isApproved
                        ? const Color(0xFF059669)
                        : const Color(0xFFD97706),
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '응답자 #${item.idNumber}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F172A),
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '@${item.university}',
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF475569),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Text(
                            '소요 ${item.duration}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF64748B),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const Text(
                            ' · ',
                            style: TextStyle(color: Color(0xFFCBD5E1)),
                          ),
                          Flexible(
                            child: Text(
                              item.qualityNote,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: item.isApproved
                                    ? const Color(0xFF059669)
                                    : const Color(0xFFD97706),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: item.isApproved ? null : onApprove,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: item.isApproved
                    ? const Color(0xFFECFDF5)
                    : const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: item.isApproved
                      ? const Color(0xFFA7F3D0)
                      : const Color(0xFFFDE68A),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!item.isApproved) ...[
                    const Icon(
                      Icons.touch_app_rounded,
                      size: 12,
                      color: Color(0xFFB45309),
                    ),
                    const SizedBox(width: 3),
                  ],
                  Text(
                    item.isApproved ? '승인 완료' : '포인트 승인',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: item.isApproved
                          ? const Color(0xFF059669)
                          : const Color(0xFFB45309),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 3-4. 내 설문 현황 하단 고정 CTA 버튼
class _MySurveyBottomCta extends StatelessWidget {
  const _MySurveyBottomCta();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('구글 스프레드시트 응답 원본 링크를 엽니다 (데모 안내)'),
                duration: Duration(seconds: 2),
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF059669),
            foregroundColor: Colors.white,
            elevation: 2,
            shadowColor: const Color(0x66059669),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.description_outlined, size: 20, color: Colors.white),
              SizedBox(width: 6),
              Text(
                '구글 폼 수집 데이터 확인하기',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// [모달 및 바텀시트 컴포넌트]
// ============================================================================

/// 1. 학교 웹메일 인증 상세 모달 다이얼로그
void _showStudentVerificationDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: Colors.white,
      contentPadding: const EdgeInsets.fromLTRB(22, 22, 22, 16),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Color(0xFFEFF6FF),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.verified_user_rounded,
              color: Color(0xFF2563EB),
              size: 36,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            '캠퍼스 웹메일 인증 완료',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            '공식 대학 웹메일 계정으로 재학생 신분이 안전하게 검증되었습니다.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              color: Color(0xFF64748B),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: const Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('인증 소속', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                    Text('소프트웨어학부', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF0F172A))),
                  ],
                ),
                SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('인증 계정', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                    Text('student@university.ac.kr', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF2563EB))),
                  ],
                ),
                SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('인증 일시', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                    Text('2026.11.20 14:30', style: TextStyle(fontSize: 12, color: Color(0xFF475569))),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            child: const Text('확인', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ),
      ],
    ),
  );
}

/// 2. 앱 설정 및 가이드 바텀시트
void _showSettingsBottomSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (modalContext) => StatefulBuilder(
      builder: (context, setModalState) {
        bool pushNotification = true;
        bool pointNotification = true;

        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '앱 설정 및 가이드',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                        letterSpacing: -0.3,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: Color(0xFF64748B)),
                      onPressed: () => Navigator.pop(modalContext),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // 알림 설정 (Clean Row 형태)
                const Text(
                  '알림 설정',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '새로운 설문 피드 알림',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1E293B)),
                    ),
                    Switch(
                      value: pushNotification,
                      activeThumbColor: const Color(0xFF2563EB),
                      onChanged: (val) => setModalState(() => pushNotification = val),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '포인트 정산 및 승인 알림',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1E293B)),
                    ),
                    Switch(
                      value: pointNotification,
                      activeThumbColor: const Color(0xFF2563EB),
                      onChanged: (val) => setModalState(() => pointNotification = val),
                    ),
                  ],
                ),
                const Divider(height: 20),

                // 포인트 가이드
                const Text(
                  '포인트 적립 / 차감 기준',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: const Column(
                    children: [
                      Row(
                        children: [
                          Icon(Icons.add_circle_outline_rounded, color: Color(0xFF2563EB), size: 16),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '설문 1회 응답 완료: +10 P 적립',
                              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(Icons.remove_circle_outline_rounded, color: Color(0xFFE11D48), size: 16),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '내 설문 1건 등록: -30 P 차감 (30명 수집)',
                              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // 로그아웃 안내 버튼
                Center(
                  child: TextButton(
                    onPressed: () {
                      Navigator.pop(modalContext);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('데모 환경입니다 (로그아웃 미지원)')),
                      );
                    },
                    child: const Text('로그아웃', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

/// 3. 신규 설문 등록 폼 바텀시트
class _SurveyRegistrationBottomSheet extends StatefulWidget {
  final VoidCallback onRegistered;

  const _SurveyRegistrationBottomSheet({required this.onRegistered});

  @override
  State<_SurveyRegistrationBottomSheet> createState() =>
      _SurveyRegistrationBottomSheetState();
}

class _SurveyRegistrationBottomSheetState
    extends State<_SurveyRegistrationBottomSheet> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _urlController = TextEditingController();
  String _selectedDuration = '5분';
  bool _hasThumbnail = false;

  @override
  void dispose() {
    _titleController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 드래그 핸들
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 헤더
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '내 설문 등록하기',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                        letterSpacing: -0.3,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '사비 지출 0원 · 보유 20P / 30P 사용',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF64748B),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: Color(0xFF64748B)),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // 1. 설문 제목 입력칸
            const Text(
              '설문 제목',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                hintText: '설문 제목을 입력하세요 (예: AI 코딩 툴 만족도 조사)',
                hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 2. 구글 폼 URL 입력칸
            const Text(
              '구글 폼 URL',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _urlController,
              decoration: InputDecoration(
                hintText: '구글 폼 또는 네이버 폼 URL (https://forms.gle/...)',
                hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 3. 예상 소요 시간 선택 칩
            const Text(
              '예상 소요 시간',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: ['3분', '5분', '10분'].map((time) {
                final isSelected = _selectedDuration == time;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(time),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _selectedDuration = time);
                      }
                    },
                    selectedColor: const Color(0xFF2563EB),
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : const Color(0xFF475569),
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                    backgroundColor: const Color(0xFFF1F5F9),
                    side: BorderSide(
                      color: isSelected ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // 4. 대표 썸네일 이미지 첨부 플레이스홀더 박스
            const Text(
              '대표 썸네일 첨부 (선택)',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: () {
                setState(() => _hasThumbnail = !_hasThumbnail);
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                decoration: BoxDecoration(
                  color: _hasThumbnail ? const Color(0xFFEFF6FF) : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _hasThumbnail ? const Color(0xFF2563EB) : const Color(0xFFCBD5E1),
                    width: _hasThumbnail ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: _hasThumbnail ? const Color(0xFFDBEAFE) : const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        _hasThumbnail ? Icons.check_circle_rounded : Icons.add_photo_alternate_outlined,
                        color: const Color(0xFF2563EB),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _hasThumbnail ? '대표 썸네일 첨부 완료 (poster.jpg)' : '대표 썸네일 이미지 첨부',
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            '권장 규격: 1:1 정사각형 (72x72 이상)',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      _hasThumbnail ? '변경' : '선택',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2563EB),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),

            // 5. '30P 차감하고 등록하기' 버튼
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  widget.onRegistered();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  '30P 차감하고 등록하기',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
