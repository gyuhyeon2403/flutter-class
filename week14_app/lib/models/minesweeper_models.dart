/// 지뢰찾기 게임의 난이도 설정을 정의합니다.
enum Difficulty {
  /// 초급 난이도 (9×9 보드, 지뢰 10개).
  beginner(label: '초급', rows: 9, columns: 9, mineCount: 10),

  /// 중급 난이도 (16×16 보드, 지뢰 40개).
  intermediate(label: '중급', rows: 16, columns: 16, mineCount: 40),

  /// 고급 난이도 (16×30 보드, 지뢰 99개).
  expert(label: '고급', rows: 16, columns: 30, mineCount: 99);

  /// [Difficulty] 열거형 상수를 생성합니다.
  const Difficulty({
    required this.label,
    required this.rows,
    required this.columns,
    required this.mineCount,
  });

  /// 사용자에게 표시할 한국어 난이도 이름입니다.
  final String label;

  /// 보드의 세로 행 수입니다.
  final int rows;

  /// 보드의 가로 열 수입니다.
  final int columns;

  /// 보드에 배치되는 총 지뢰 개수입니다.
  final int mineCount;
}

/// 지뢰찾기 게임의 현재 진행 상태를 나타냅니다.
enum GameStatus {
  /// 첫 칸을 열기 전 대기 상태입니다.
  ready,

  /// 게임이 진행 중인 상태입니다.
  playing,

  /// 지뢰가 없는 모든 칸을 열어 승리한 상태입니다.
  won,

  /// 지뢰가 있는 칸을 열어 패배한 상태입니다.
  lost,
}

/// 게임 인원 모드를 나타냅니다.
enum GameMode {
  /// 혼자서 기록에 도전하는 1인 플레이 모드입니다.
  solo(label: '1인 플레이'),

  /// 두 명이 번갈아가며 플레이하는 2인 대전 모드입니다.
  twoPlayer(label: '2인 대전');

  /// [GameMode] 열거형 상수를 생성합니다.
  const GameMode({required this.label});

  /// 사용자에게 표시할 한국어 모드 이름입니다.
  final String label;
}

/// 2인 대전 모드에서 플레이어를 구분합니다.
enum Player {
  /// 첫 번째 플레이어입니다.
  player1(label: '플레이어 1'),

  /// 두 번째 플레이어입니다.
  player2(label: '플레이어 2');

  /// [Player] 열거형 상수를 생성합니다.
  const Player({required this.label});

  /// 사용자에게 표시할 한국어 플레이어 이름입니다.
  final String label;

  /// 상대 플레이어를 반환합니다.
  Player get opponent =>
      this == Player.player1 ? Player.player2 : Player.player1;
}

/// 사용자의 보드 터치 입력 동작 모드를 나타냅니다.
enum InteractionMode {
  /// 선택한 칸을 여는 모드입니다.
  reveal,

  /// 선택한 칸에 깃발을 꽂거나 해제하는 모드입니다.
  flag,
}

/// 지뢰찾기 보드의 개별 칸 상태를 나타내는 불변 모델입니다.
class MinesweeperCell {
  /// [MinesweeperCell] 인스턴스를 생성합니다.
  const MinesweeperCell({
    this.hasMine = false,
    this.isRevealed = false,
    this.isFlagged = false,
    this.adjacentMines = 0,
  });

  /// 이 칸에 지뢰가 매설되어 있는지 여부입니다.
  final bool hasMine;

  /// 이 칸이 이미 열렸는지 여부입니다.
  final bool isRevealed;

  /// 이 칸에 깃발이 꽂혀 있는지 여부입니다.
  final bool isFlagged;

  /// 인접한 8개 칸에 있는 지뢰 개수입니다.
  final int adjacentMines;

  /// 일부 속성만 변경한 새로운 [MinesweeperCell] 복사본을 반환합니다.
  MinesweeperCell copyWith({
    bool? hasMine,
    bool? isRevealed,
    bool? isFlagged,
    int? adjacentMines,
  }) {
    return MinesweeperCell(
      hasMine: hasMine ?? this.hasMine,
      isRevealed: isRevealed ?? this.isRevealed,
      isFlagged: isFlagged ?? this.isFlagged,
      adjacentMines: adjacentMines ?? this.adjacentMines,
    );
  }
}
