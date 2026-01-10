<img src="https://raw.githubusercontent.com/wiki/pota-gon/RPGMakerMZ/images/ChangeSlot/ChangeSlot.png" width=50%>

# 装備スロット変更 Ver1.4.7(2025/7/22)
[ダウンロード(ChangeSlot.js)](https://raw.githubusercontent.com/pota-gon/RPGMakerMZ/refs/heads/main/plugins/3_Game/Equip/ChangeSlot.js)

## 概要
装備スロットを複数設定可能にします

## 使い方
パラメータ(装備スロット)に装備タイプを設定することで  
装飾品を2つにするなど装備スロットを複数にすることが出来ます  
※ 導入時の設定は、装飾品が2つになる設定です

### 装備タイプの設定方法について
データベースの「タイプ」から設定できます  
以下は、設定を変更していない場合の番号です

1. 武器
2. 盾
3. 頭
4. 身体
5. 装飾品

## パラメータ

### 装備タイプバグ修正 (FixStatusEquipOver)
装備タイプで、ステータス画面が7つ以上のとき、キーボードで7つ目以降を表示できないバグ修正

#### 修正しない (false)
<img src="https://raw.githubusercontent.com/wiki/pota-gon/RPGMakerMZ/images/ChangeSlot/ChangeSlot1.png" width=50%><img src="https://raw.githubusercontent.com/wiki/pota-gon/RPGMakerMZ/images/ChangeSlot/ChangeSlot2.png" width=50%>

#### 修正する (true)
<img src="https://raw.githubusercontent.com/wiki/pota-gon/RPGMakerMZ/images/ChangeSlot/ChangeSlot3.png" width=50%><img src="https://raw.githubusercontent.com/wiki/pota-gon/RPGMakerMZ/images/ChangeSlot/ChangeSlot4.png" width=50%>
