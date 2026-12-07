int redPush;        // P1（赤）が押し込んだ量
int bluePush;       // P2（青）が押し込んだ量
int elapsedFrames;  // 対戦開始からの経過フレーム数
int scene;          // 0: タイトル画面, 1: 対戦画面
int timeLeft;       // 残り時間（秒）
boolean isGameOver; // 試合が終わったら true
int redFlash;       // 赤の矢印を明るく光らせる残りフレーム数
int blueFlash;      // 青の矢印を明るく光らせる残りフレーム数
final int FLASH_FRAMES = 5; // 連打1回で光らせるフレーム数


void setup() {
  size(2000, 800);

  scene=0;
  isGameOver=false;

  textSize(100);
  textAlign(CENTER);
  stroke(255);

  PFont font = createFont(findJapaneseFont(), 100);// 日本語フォント
  textFont(font);
}


// OSごとに入っている日本語フォントを探す
String findJapaneseFont() {
  String[] candidates = {
    "Meiryo", // Windows
    "Yu Gothic", // Windows
    "MS Gothic", // Windows
    "Hiragino Sans", // macOS
    "Hiragino Kaku Gothic ProN", // macOS
    "Noto Sans CJK JP", // Linux
    "Noto Sans JP",
    "IPAGothic", // Linux
    "TakaoGothic"  // Linux
  };
  String[] installed = PFont.list();
  for (String name : candidates) {
    for (String f : installed) {
      if (f.equals(name)) {
        return name;
      }
    }
  }
  println("日本語フォントが見つかりませんでした。文字化けする場合は data フォルダにフォントを置いてください。");
  return "SansSerif";
}


void draw() {

  // ===== scene0: タイトル画面 =====
  if (scene==0) {
    background(130);
    fill(255);
    text("連打ゲーム！！", 1000, 100);

    text("P1", 100, 280);
    fill(255, 0, 0);
    text("(赤色)", 300, 280);
    fill(255);
    text("と", 500, 280);
    text("P2", 630, 280);
    fill(0, 0, 255);
    text("(青色)", 820, 280);
    fill(255);
    text("が連打で勝負！", 1300, 280);

    text("'Enter'でスタート", 450, 430);

    text("矢印で相手を押し込んだほうの勝ち", 840, 580);

    text("リアルファイト（相手への妨害）推奨！！", 990, 730);


    if (keyPressed) {
      if (key == ENTER || key == RETURN) {// Mac の Enter キーは RETURN
        scene = 1;
      }
    }
  }

  // ===== scene1: 対戦画面 =====
  if (scene==1) {

    frameRate(60);
    background(130);
    noStroke();

    // 赤と青の矢印がぶつかる位置（中央線 x=1000 から押し込んだ分だけずれる）
    int tip = 1000 + redPush - bluePush;

    if (blueFlash > 0) {
      fill(30, 144, 255);// 青（連打中は明るく）
      blueFlash--;
    } else {
      fill(0, 0, 255);// 青
    }
    // P2（青）の矢印
    rect(tip+200, 450, 9000, 200);
    triangle(tip, 550, tip+200, 400, tip+200, 700);

    if (redFlash > 0) {
      fill(255, 20, 147);// 赤（連打中は明るく）
      redFlash--;
    } else {
      fill(255, 0, 0);// 赤
    }
    // P1（赤）の矢印
    quad(tip-10000, 450, tip-200, 450, tip-200, 650, tip-10000, 650);
    triangle(tip, 550, tip-200, 400, tip-200, 700);
    fill(255);

    rect(1000, 400, 5, 300);// 中央線


    // 残り時間の計算（制限時間 25 秒、60 フレーム = 1 秒）
    timeLeft=(25)-elapsedFrames / 60;
    elapsedFrames=elapsedFrames+1;
    if (!isGameOver) {
      fill(255);
      text("残り時間", 1000, 180);
      text(timeLeft, 1000, 300);
      text("連打!", 410, 180);
      text("連打!", 1590, 180);
    }

    if (!isGameOver) {
      fill(255, 0, 0);
      text("A", 400, 300);
      fill(0, 0, 255);
      text("L", 1600, 300);
    }

    if (timeLeft==0) {// 時間切れで試合終了
      isGameOver=true;
    }


    // 結果表示
    if (isGameOver) {
      if (tip > 1000) {// P1 の勝ち
        text("P1", 600, 200);
        fill(255, 0, 0);
        text("Win", 600, 300);
        fill(255);
        text("P2", 1400, 200);
        fill(0, 0, 255);
        text("Lose", 1400, 300);
      } else if (tip < 1000) {// P2 の勝ち
        text("P1", 600, 200);
        fill(0, 0, 255);
        text("Lose", 600, 300);
        fill(255);
        text("P2", 1400, 200);
        fill(255, 0, 0);
        text("Win", 1400, 300);
      } else {// 引き分け
        fill(0, 128, 0);
        text("Draw", 1000, 300);
      }
    }
  }
}


// キーを離したときに 1 回分押し込む（押しっぱなしでは進まない）
void keyReleased() {

  if (scene==1) {// 対戦中のみ
    if (!isGameOver) {
      if (key == 'a' || key == 'A') {// 大文字も受け付ける（Caps Lock 対策）
        redPush=redPush+30;
        redFlash = FLASH_FRAMES;// 描画は draw() で行う
      }

      if (key == 'l' || key == 'L') {
        bluePush=bluePush+30;
        blueFlash = FLASH_FRAMES;
      }
    }
  }
}
