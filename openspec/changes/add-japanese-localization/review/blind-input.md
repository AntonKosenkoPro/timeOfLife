# Blind back-translation input — Japanese (opaque IDs)

Back-translate each candidate into natural English. Rules:
- You see ONLY the Japanese candidate + neutral usage context. No source, no key, no rationale.
- Preserve every placeholder verbatim (%@, %d, %1$d, %2$d, %lld, %#@entries@).
- Keep technical tokens unchanged: Lifio, OK, Debug, Internal.
- Keep search-syntax tokens unchanged: in:, started:, ended:, duration:, has:,
  name, categories, notes, AND/OR, -has:, HH:MM, HH:MM:SS, has:notes, has:category.
- Fixture values are examples only, never part of the translation.

Family/record: back-translator TBD (distinct from translator and judge).

## J001
- Context: app identity label.
- Candidate: Lifio
- Placeholders: no placeholders — translate as-is

## J002
- Context: welcome screen.
- Candidate: あなたの時間を記録します。
- Placeholders: no placeholders — translate as-is

## J003
- Context: welcome screen.
- Candidate: メールアドレスで続ける
- Placeholders: no placeholders — translate as-is

## J004
- Context: launch gate screen.
- Candidate: 記録を始めるにはログインしてください
- Placeholders: no placeholders — translate as-is

## J005
- Context: welcome screen.
- Candidate: アカウントなしで続ける
- Placeholders: no placeholders — translate as-is

## J006
- Context: welcome screen.
- Candidate: アカウントはデバイス間で同期する場合のみ必要です。
- Placeholders: no placeholders — translate as-is

## J007
- Context: profile screen.
- Candidate: 同期を有効にする
- Placeholders: no placeholders — translate as-is

## J008
- Context: profile screen.
- Candidate: 同期を有効にするまで、履歴はこのデバイスに保存されます。
- Placeholders: no placeholders — translate as-is

## J009
- Context: guest data screen.
- Candidate: ローカルデータを削除
- Placeholders: no placeholders — translate as-is

## J010
- Context: guest data screen.
- Candidate: ローカルデータを削除しますか？
- Placeholders: no placeholders — translate as-is

## J011
- Context: guest data screen.
- Candidate: このデバイス上のすべての時間エントリ、タスク、カテゴリ、下書き、保留中のローカルデータを完全に削除します。アカウントは使用していないため、同期や復元はできません。
- Placeholders: no placeholders — translate as-is

## J012
- Context: sync enrollment sheet.
- Candidate: 同期を有効にする
- Placeholders: no placeholders — translate as-is

## J013
- Context: sync enrollment sheet.
- Candidate: このデバイス上の履歴、カテゴリ、タスクはアカウントに自動的に追加されます。既存のアカウントデータは保持されます。
- Placeholders: no placeholders — translate as-is

## J014
- Context: sync enrollment sheet.
- Candidate: アカウントを準備しています…
- Placeholders: no placeholders — translate as-is

## J015
- Context: sync enrollment sheet.
- Candidate: キャンセル
- Placeholders: no placeholders — translate as-is

## J016
- Context: sync enrollment sheet.
- Candidate: 再試行
- Placeholders: no placeholders — translate as-is

## J017
- Context: sync enrollment sheet.
- Candidate: アカウントを準備できませんでした。接続を確認して再試行してください。
- Placeholders: no placeholders — translate as-is

## J018
- Context: sync enrollment sheet.
- Candidate: 同期の設定は既に進行中です。
- Placeholders: no placeholders — translate as-is

## J019
- Context: sync enrollment sheet.
- Candidate: インポートするデバイス上の履歴がありません。
- Placeholders: no placeholders — translate as-is

## J020
- Context: sync enrollment sheet.
- Candidate: 同期の設定はキャンセルされました。
- Placeholders: no placeholders — translate as-is

## J021
- Context: sync enrollment sheet.
- Candidate: 同期の設定は利用できません。再試行してください。
- Placeholders: no placeholders — translate as-is

## J022
- Context: track screen, chip.
- Candidate: %@を再開
- Placeholders: %@ → e.g. “Gym”

## J023
- Context: email entry screen.
- Candidate: メールアドレスで続ける
- Placeholders: no placeholders — translate as-is

## J024
- Context: email entry screen.
- Candidate: メールアドレス
- Placeholders: no placeholders — translate as-is

## J025
- Context: email entry screen.
- Candidate: メールアドレスを入力すると、ワンタイムコードをお送りします。
- Placeholders: no placeholders — translate as-is

## J026
- Context: email entry screen.
- Candidate: 続ける
- Placeholders: no placeholders — translate as-is

## J027
- Context: code entry screen.
- Candidate: コードを入力
- Placeholders: no placeholders — translate as-is

## J028
- Context: code entry screen.
- Candidate: %@に送信された6桁のコードを入力してください
- Placeholders: %@ → e.g. “Gym”

## J029
- Context: code entry screen.
- Candidate: コードを再送
- Placeholders: no placeholders — translate as-is

## J030
- Context: code entry screen.
- Candidate: %d秒後にコードを再送できます
- Placeholders: %d → e.g. 3

## J031
- Context: code entry screen.
- Candidate: ワンタイムコード、%d桁
- Placeholders: %d → e.g. 3

## J032
- Context: code entry screen.
- Candidate: ダブルタップで編集
- Placeholders: no placeholders — translate as-is

## J033
- Context: sign-out control.
- Candidate: キャンセル
- Placeholders: no placeholders — translate as-is

## J034
- Context: account screen.
- Candidate: アカウント
- Placeholders: no placeholders — translate as-is

## J035
- Context: account screen.
- Candidate: アカウント
- Placeholders: no placeholders — translate as-is

## J036
- Context: account screen.
- Candidate: サインアウトしてもこのデバイスのデータは保持されます。再度サインインすると復元されます。
- Placeholders: no placeholders — translate as-is

## J037
- Context: account screen.
- Candidate: このデバイス
- Placeholders: no placeholders — translate as-is

## J038
- Context: account screen.
- Candidate: このアカウントのデータをこのデバイスからのみ削除し、サインアウトします。同期済みデータはリレーに残ります。
- Placeholders: no placeholders — translate as-is

## J039
- Context: account screen.
- Candidate: ローカルデータを削除
- Placeholders: no placeholders — translate as-is

## J040
- Context: account screen.
- Candidate: サインアウトしますか？
- Placeholders: no placeholders — translate as-is

## J041
- Context: account screen.
- Candidate: このデバイスでサインアウトします。データはこのデバイスとリレーに残ります。
- Placeholders: no placeholders — translate as-is

## J042
- Context: account screen.
- Candidate: 完全な削除
- Placeholders: no placeholders — translate as-is

## J043
- Context: account screen.
- Candidate: Lifioアカウントと同期済みデータを完全に削除し、このデバイス上のこのアカウントのデータも削除します。他のデバイスはサインアウトされます。
- Placeholders: no placeholders — translate as-is

## J044
- Context: account screen.
- Candidate: アカウントとローカルデータを削除しますか？
- Placeholders: no placeholders — translate as-is

## J045
- Context: account screen.
- Candidate: Lifioアカウントとすべての同期済みエントリ、カテゴリ、メモを完全に削除し、このデバイスからこのアカウントのデータを削除します。他のデバイスはサインアウトされます。
- Placeholders: no placeholders — translate as-is

## J046
- Context: account screen.
- Candidate: アカウントとローカルデータを削除
- Placeholders: no placeholders — translate as-is

## J047
- Context: account screen.
- Candidate: アカウントを削除しています…
- Placeholders: no placeholders — translate as-is

## J048
- Context: account screen.
- Candidate: アカウントを削除できませんでした。再試行してください。
- Placeholders: no placeholders — translate as-is

## J049
- Context: account screen.
- Candidate: アカウントを削除できませんでした
- Placeholders: no placeholders — translate as-is

## J050
- Context: account screen.
- Candidate: オフラインです。接続して再試行してください。
- Placeholders: no placeholders — translate as-is

## J051
- Context: account screen.
- Candidate: オフラインです
- Placeholders: no placeholders — translate as-is

## J052
- Context: account screen.
- Candidate: アカウントはまだ存在します。データは削除されませんでした。
- Placeholders: no placeholders — translate as-is

## J053
- Context: account screen.
- Candidate: アカウントはまだ存在します
- Placeholders: no placeholders — translate as-is

## J054
- Context: account screen.
- Candidate: アカウントは削除されました。Apple認証の解除はまだ進行中で、自動的に完了します。
- Placeholders: no placeholders — translate as-is

## J055
- Context: account screen.
- Candidate: アカウントのクリーンアップを完了
- Placeholders: no placeholders — translate as-is

## J056
- Context: account screen.
- Candidate: アカウントは削除されましたが、一部のローカルデータを削除できませんでした。今すぐクリーンアップを再試行してください。
- Placeholders: no placeholders — translate as-is

## J057
- Context: account screen.
- Candidate: 今すぐクリーンアップ
- Placeholders: no placeholders — translate as-is

## J058
- Context: shared fragment.
- Candidate: と
- Placeholders: no placeholders — translate as-is

## J059
- Context: validation message.
- Candidate: メールアドレスを入力してください。
- Placeholders: no placeholders — translate as-is

## J060
- Context: validation message.
- Candidate: メールアドレスは
- Placeholders: no placeholders — translate as-is

## J061
- Context: validation message.
- Candidate: 有効なメールアドレス形式にしてください
- Placeholders: no placeholders — translate as-is

## J062
- Context: validation message.
- Candidate: 254文字以内にしてください
- Placeholders: no placeholders — translate as-is

## J063
- Context: validation message.
- Candidate: コードを入力してください。
- Placeholders: no placeholders — translate as-is

## J064
- Context: validation message.
- Candidate: コードは
- Placeholders: no placeholders — translate as-is

## J065
- Context: validation message.
- Candidate: 6桁のコードにしてください
- Placeholders: no placeholders — translate as-is

## J066
- Context: error banner.
- Candidate: 入力内容を確認してください。
- Placeholders: no placeholders — translate as-is

## J067
- Context: error banner.
- Candidate: サーバーでエラーが発生しました。再試行してください。
- Placeholders: no placeholders — translate as-is

## J068
- Context: error banner.
- Candidate: 試行回数が多すぎます。しばらくしてから再試行してください。
- Placeholders: no placeholders — translate as-is

## J069
- Context: error banner.
- Candidate: コードが正しくありません。再試行してください。
- Placeholders: no placeholders — translate as-is

## J070
- Context: error banner.
- Candidate: このコードは有効期限が切れています。新しいコードをリクエストしてください。
- Placeholders: no placeholders — translate as-is

## J071
- Context: error banner.
- Candidate: 試行回数が多すぎます。新しいコードをリクエストしてください。
- Placeholders: no placeholders — translate as-is

## J072
- Context: error banner.
- Candidate: セッションの有効期限が切れました。再度サインインしてください。
- Placeholders: no placeholders — translate as-is

## J073
- Context: error banner.
- Candidate: セキュリティのためセッションは無効になりました。再度サインインしてください。
- Placeholders: no placeholders — translate as-is

## J074
- Context: error banner.
- Candidate: オフラインです。
- Placeholders: no placeholders — translate as-is

## J075
- Context: error banner.
- Candidate: 問題が発生しました。再試行してください。
- Placeholders: no placeholders — translate as-is

## J076
- Context: error banner.
- Candidate: セッションの有効期限が切れました。再度サインインしてください。
- Placeholders: no placeholders — translate as-is

## J077
- Context: error banner.
- Candidate: デバイス情報がありません。アプリを更新して再試行してください。
- Placeholders: no placeholders — translate as-is

## J078
- Context: error banner.
- Candidate: セッションの有効期限が切れました。再度サインインしてください。
- Placeholders: no placeholders — translate as-is

## J079
- Context: error banner.
- Candidate: セッションは既に更新されています。再試行してください。
- Placeholders: no placeholders — translate as-is

## J080
- Context: error banner.
- Candidate: サインインの競合が発生しました。再試行してください。
- Placeholders: no placeholders — translate as-is

## J081
- Context: error banner.
- Candidate: Appleでサインインは一時的に利用できません。しばらくしてから再試行してください。
- Placeholders: no placeholders — translate as-is

## J082
- Context: error banner.
- Candidate: Appleでのサインインに失敗しました。再試行してください。
- Placeholders: no placeholders — translate as-is

## J083
- Context: sign-in button.
- Candidate: Appleでサインイン
- Placeholders: no placeholders — translate as-is

## J084
- Context: sign-in button.
- Candidate: Appleでのサインインに失敗しました。再試行してください。
- Placeholders: no placeholders — translate as-is

## J085
- Context: timer screen.
- Candidate: 開始
- Placeholders: no placeholders — translate as-is

## J086
- Context: timer screen.
- Candidate: 停止
- Placeholders: no placeholders — translate as-is

## J087
- Context: timer screen.
- Candidate: タイマーを停止してエントリを保存します
- Placeholders: no placeholders — translate as-is

## J088
- Context: timer screen.
- Candidate: アクティビティ名を入力して開始
- Placeholders: no placeholders — translate as-is

## J089
- Context: timer screen.
- Candidate: 何に取り組みましたか？
- Placeholders: no placeholders — translate as-is

## J090
- Context: timer screen.
- Candidate: 保存しました
- Placeholders: no placeholders — translate as-is

## J091
- Context: timer screen.
- Candidate: 保存しています…
- Placeholders: no placeholders — translate as-is

## J092
- Context: timer screen.
- Candidate: 実行中
- Placeholders: no placeholders — translate as-is

## J093
- Context: timer screen.
- Candidate: 準備完了
- Placeholders: no placeholders — translate as-is

## J094
- Context: timer screen.
- Candidate: 最近
- Placeholders: no placeholders — translate as-is

## J095
- Context: timer screen.
- Candidate: 記録したアクティビティはここに表示されます。
- Placeholders: no placeholders — translate as-is

## J096
- Context: timer screen.
- Candidate: %@を選択
- Placeholders: %@ → e.g. “Gym”

## J097
- Context: timer screen.
- Candidate: タイマーを停止して保存
- Placeholders: no placeholders — translate as-is

## J098
- Context: timer screen.
- Candidate: %@、タイマー実行中
- Placeholders: %@ → e.g. “Gym”

## J099
- Context: timer screen.
- Candidate: %@に開始
- Placeholders: %@ → e.g. “Gym”

## J100
- Context: timer screen.
- Candidate: 昨日%@に開始
- Placeholders: %@ → e.g. “Gym”

## J101
- Context: timer screen.
- Candidate: 開始時刻
- Placeholders: no placeholders — translate as-is

## J102
- Context: timer screen.
- Candidate: 今日
- Placeholders: no placeholders — translate as-is

## J103
- Context: timer screen.
- Candidate: 昨日
- Placeholders: no placeholders — translate as-is

## J104
- Context: timer screen.
- Candidate: 開始時刻を確定
- Placeholders: no placeholders — translate as-is

## J105
- Context: timer screen.
- Candidate: 開始を15分遅らせる
- Placeholders: no placeholders — translate as-is

## J106
- Context: timer screen.
- Candidate: 開始を30分遅らせる
- Placeholders: no placeholders — translate as-is

## J107
- Context: system live surface.
- Candidate: %@を保存しました
- Placeholders: %@ → e.g. “Gym”

## J108
- Context: tab bar.
- Candidate: 記録
- Placeholders: no placeholders — translate as-is

## J109
- Context: tab bar.
- Candidate: 履歴
- Placeholders: no placeholders — translate as-is

## J110
- Context: tab bar.
- Candidate: インサイト
- Placeholders: no placeholders — translate as-is

## J111
- Context: profile screen.
- Candidate: プロフィール
- Placeholders: no placeholders — translate as-is

## J112
- Context: profile screen.
- Candidate: アカウント
- Placeholders: no placeholders — translate as-is

## J113
- Context: profile screen.
- Candidate: サインアウト
- Placeholders: no placeholders — translate as-is

## J114
- Context: profile screen.
- Candidate: 今すぐ同期
- Placeholders: no placeholders — translate as-is

## J115
- Context: profile screen.
- Candidate: 同期しています…
- Placeholders: no placeholders — translate as-is

## J116
- Context: profile screen.
- Candidate: 同期が完了しました
- Placeholders: no placeholders — translate as-is

## J117
- Context: profile screen.
- Candidate: %@前
- Placeholders: %@ → e.g. “Gym”

## J118
- Context: profile screen.
- Candidate: 1分以内
- Placeholders: no placeholders — translate as-is

## J119
- Context: profile screen.
- Candidate: 同期に失敗しました。再試行してください。
- Placeholders: no placeholders — translate as-is

## J120
- Context: profile screen.
- Candidate: カテゴリ
- Placeholders: no placeholders — translate as-is

## J121
- Context: profile screen.
- Candidate: このデバイス上
- Placeholders: no placeholders — translate as-is

## J122
- Context: profile screen.
- Candidate: カテゴリと時間エントリはこのデバイスに保存されます。同期は任意です。
- Placeholders: no placeholders — translate as-is

## J123
- Context: profile screen.
- Candidate: ローカルデータを消去
- Placeholders: no placeholders — translate as-is

## J124
- Context: profile screen.
- Candidate: ローカルデータを消去しますか？
- Placeholders: no placeholders — translate as-is

## J125
- Context: profile screen.
- Candidate: このデバイス上のすべてのカテゴリ、エントリ、保留中の同期データを完全に削除し、サインアウトします。
- Placeholders: no placeholders — translate as-is

## J126
- Context: profile screen.
- Candidate: 消去
- Placeholders: no placeholders — translate as-is

## J127
- Context: profile screen.
- Candidate: キャンセル
- Placeholders: no placeholders — translate as-is

## J128
- Context: profile screen.
- Candidate: Debug
- Placeholders: no placeholders — translate as-is

## J129
- Context: profile screen.
- Candidate: Internal
- Placeholders: no placeholders — translate as-is

## J130
- Context: history screen.
- Candidate: まだ何もありません
- Placeholders: no placeholders — translate as-is

## J131
- Context: history screen.
- Candidate: 完了したセッションがここにタイムラインとして表示されます。
- Placeholders: no placeholders — translate as-is

## J132
- Context: insights screen.
- Candidate: まだ何もありません
- Placeholders: no placeholders — translate as-is

## J133
- Context: insights screen.
- Candidate: 少し記録するとパターンが見えてきます。
- Placeholders: no placeholders — translate as-is

## J134
- Context: history screen.
- Candidate: 今日
- Placeholders: no placeholders — translate as-is

## J135
- Context: history screen.
- Candidate: 昨日
- Placeholders: no placeholders — translate as-is

## J136
- Context: history screen.
- Candidate: 進行中
- Placeholders: no placeholders — translate as-is

## J137
- Context: history screen.
- Candidate: 記録
- Placeholders: no placeholders — translate as-is

## J138
- Context: history screen.
- Candidate: メモあり
- Placeholders: no placeholders — translate as-is

## J139
- Context: history screen.
- Candidate: 一致
- Placeholders: no placeholders — translate as-is

## J140
- Context: history screen.
- Candidate: 名前とカテゴリでエントリを検索
- Placeholders: no placeholders — translate as-is

## J141
- Context: history screen.
- Candidate: 一致するエントリがありません
- Placeholders: no placeholders — translate as-is

## J142
- Context: history screen.
- Candidate: 別の言葉や日付で試してください。
- Placeholders: no placeholders — translate as-is

## J143
- Context: history screen.
- Candidate: 検索をクリア
- Placeholders: no placeholders — translate as-is

## J144
- Context: history screen.
- Candidate: 例：morning gym in:name,notes started:2026-10-01..2026-10-31 OR swim has:notes
- Placeholders: no placeholders — translate as-is

## J145
- Context: history screen.
- Candidate: メモ：
- Placeholders: no placeholders — translate as-is

## J146
- Context: history screen.
- Candidate: 不明な修飾子「%@」です。in:、started:、ended:、duration:、has:を使ってください。
- Placeholders: %@ → e.g. “Gym”

## J147
- Context: history screen.
- Candidate: 不明なフィールド「%@」です。name、categories、notesを使ってください。
- Placeholders: %@ → e.g. “Gym”

## J148
- Context: history screen.
- Candidate: 「%@」の後に値を入力してください。
- Placeholders: %@ → e.g. “Gym”

## J149
- Context: history screen.
- Candidate: 引用符が閉じられていません。すべての \" を閉じ、フレーズ内では \\\" または \\\\ を使ってください。
- Placeholders: no placeholders — translate as-is

## J150
- Context: history screen.
- Candidate: 「%@」の日付を確認してください。YYYY-MM-DD、YYYY-MM-DDTHH:MM:SSZ、HH:MMの形式を使ってください。
- Placeholders: %@ → e.g. “Gym”

## J151
- Context: history screen.
- Candidate: 範囲「%@」を確認してください。A..B、A..*、*..Bの形式で、古い方を先にしてください。
- Placeholders: %@ → e.g. “Gym”

## J152
- Context: history screen.
- Candidate: 「%@」を確認してください。グループ間はAND/ORを使ってください。括弧と否定修飾子（-has:notesと-has:categoryを除く）は使えません。
- Placeholders: %@ → e.g. “Gym”

## J153
- Context: history screen.
- Candidate: has:「%@」を確認してください。has:notesまたはhas:categoryを使ってください（-has:で否定）。
- Placeholders: %@ → e.g. “Gym”

## J154
- Context: history screen.
- Candidate: 「%@」の時刻を確認してください。HH:MMまたはHH:MM:SS（00:00〜23:59）を使ってください。
- Placeholders: %@ → e.g. “Gym”

## J155
- Context: history screen.
- Candidate: 「%@」の期間を確認してください。d/h/m/s単位を使ってください（例：1h、90m、2d5h、大きい単位から順に）。
- Placeholders: %@ → e.g. “Gym”

## J156
- Context: history screen.
- Candidate: オフラインです。接続して再試行してください。
- Placeholders: no placeholders — translate as-is

## J157
- Context: history screen.
- Candidate: 同期に失敗しました
- Placeholders: no placeholders — translate as-is

## J158
- Context: shared fragment.
- Candidate: OK
- Placeholders: no placeholders — translate as-is

## J159
- Context: insights screen.
- Candidate: 今日
- Placeholders: no placeholders — translate as-is

## J160
- Context: insights screen.
- Candidate: 今週
- Placeholders: no placeholders — translate as-is

## J161
- Context: insights screen.
- Candidate: 全期間
- Placeholders: no placeholders — translate as-is

## J162
- Context: insights screen.
- Candidate: カテゴリ別
- Placeholders: no placeholders — translate as-is

## J163
- Context: insights screen.
- Candidate: アクティビティ別
- Placeholders: no placeholders — translate as-is

## J164
- Context: insights screen.
- Candidate: カテゴリなし
- Placeholders: no placeholders — translate as-is

## J165
- Context: insights screen.
- Candidate: 複数のカテゴリを持つエントリは、各カテゴリに全期間が計上されます。
- Placeholders: no placeholders — translate as-is

## J166
- Context: insights screen.
- Candidate: 今日はまだ記録がありません。
- Placeholders: no placeholders — translate as-is

## J167
- Context: insights screen.
- Candidate: 今週はまだ記録がありません。
- Placeholders: no placeholders — translate as-is

## J168
- Context: log-time sheet.
- Candidate: 時間を記録
- Placeholders: no placeholders — translate as-is

## J169
- Context: log-time sheet.
- Candidate: キャンセル
- Placeholders: no placeholders — translate as-is

## J170
- Context: log-time sheet.
- Candidate: 開始
- Placeholders: no placeholders — translate as-is

## J171
- Context: log-time sheet.
- Candidate: 終了
- Placeholders: no placeholders — translate as-is

## J172
- Context: entry form.
- Candidate: エントリを編集
- Placeholders: no placeholders — translate as-is

## J173
- Context: entry form.
- Candidate: 閉じる
- Placeholders: no placeholders — translate as-is

## J174
- Context: entry form.
- Candidate: エントリを追加
- Placeholders: no placeholders — translate as-is

## J175
- Context: entry form.
- Candidate: エントリを保存
- Placeholders: no placeholders — translate as-is

## J176
- Context: entry form.
- Candidate: このエントリを削除しますか？
- Placeholders: no placeholders — translate as-is

## J177
- Context: entry form.
- Candidate: このエントリは削除されます。シェイクで元に戻せます。
- Placeholders: no placeholders — translate as-is

## J178
- Context: entry form.
- Candidate: 削除
- Placeholders: no placeholders — translate as-is

## J179
- Context: entry form.
- Candidate: このエントリは他の場所で変更されました。一度閉じて開き直してから再試行してください。
- Placeholders: no placeholders — translate as-is

## J180
- Context: entry form.
- Candidate: 名前
- Placeholders: no placeholders — translate as-is

## J181
- Context: entry form.
- Candidate: 例：ジム
- Placeholders: no placeholders — translate as-is

## J182
- Context: entry form.
- Candidate: 所要時間：%@
- Placeholders: %@ → e.g. “Gym”

## J183
- Context: entry form.
- Candidate: 終了は開始より後にしてください
- Placeholders: no placeholders — translate as-is

## J184
- Context: entry form.
- Candidate: カテゴリ
- Placeholders: no placeholders — translate as-is

## J185
- Context: entry form.
- Candidate: メモ
- Placeholders: no placeholders — translate as-is

## J186
- Context: entry form.
- Candidate: 任意のメモ
- Placeholders: no placeholders — translate as-is

## J187
- Context: history screen.
- Candidate: 時間を記録
- Placeholders: no placeholders — translate as-is

## J188
- Context: name picker.
- Candidate: 名前をクリア
- Placeholders: no placeholders — translate as-is

## J189
- Context: name picker.
- Candidate: 名前を選択
- Placeholders: no placeholders — translate as-is

## J190
- Context: name picker.
- Candidate: 一致なし — 「完了」で“%@”を新しい名前として使います。
- Placeholders: %@ → e.g. “Gym”

## J191
- Context: notes editor.
- Candidate: %@ • %d/2000
- Placeholders: %@ → e.g. “Gym”; %d → e.g. 3

## J192
- Context: notes editor.
- Candidate: %d/2000
- Placeholders: %d → e.g. 3

## J193
- Context: notes editor.
- Candidate: 今日はこんなことがあった…
- Placeholders: no placeholders — translate as-is

## J194
- Context: notes editor.
- Candidate: タイマーを停止しました
- Placeholders: no placeholders — translate as-is

## J195
- Context: notes editor.
- Candidate: 保存されていないメモの変更があります。保存前に確認しますか？
- Placeholders: no placeholders — translate as-is

## J196
- Context: notes editor.
- Candidate: メモを確認
- Placeholders: no placeholders — translate as-is

## J197
- Context: notes editor.
- Candidate: 変更を破棄
- Placeholders: no placeholders — translate as-is

## J198
- Context: category editor.
- Candidate: 仕事
- Placeholders: no placeholders — translate as-is

## J199
- Context: category editor.
- Candidate: 趣味
- Placeholders: no placeholders — translate as-is

## J200
- Context: category editor.
- Candidate: スポーツ
- Placeholders: no placeholders — translate as-is

## J201
- Context: category editor.
- Candidate: 学習
- Placeholders: no placeholders — translate as-is

## J202
- Context: category editor.
- Candidate: リラックス
- Placeholders: no placeholders — translate as-is

## J203
- Context: category editor.
- Candidate: 睡眠
- Placeholders: no placeholders — translate as-is

## J204
- Context: category editor.
- Candidate: エンターテイメント
- Placeholders: no placeholders — translate as-is

## J205
- Context: category editor.
- Candidate: 食事
- Placeholders: no placeholders — translate as-is

## J206
- Context: selection accessibility.
- Candidate: 選択済み
- Placeholders: no placeholders — translate as-is

## J207
- Context: selection accessibility.
- Candidate: 未選択
- Placeholders: no placeholders — translate as-is

## J208
- Context: selection accessibility.
- Candidate: 選択中、%d／%d
- Placeholders: %d → e.g. 3

## J209
- Context: categories list.
- Candidate: カテゴリ
- Placeholders: no placeholders — translate as-is

## J210
- Context: categories list.
- Candidate: カテゴリを追加
- Placeholders: no placeholders — translate as-is

## J211
- Context: categories list.
- Candidate: カテゴリはまだありません
- Placeholders: no placeholders — translate as-is

## J212
- Context: categories list.
- Candidate: 追加してエントリにタグを付けましょう。
- Placeholders: no placeholders — translate as-is

## J213
- Context: categories list.
- Candidate: カテゴリ
- Placeholders: no placeholders — translate as-is

## J214
- Context: categories list.
- Candidate: ダブルタップで編集。
- Placeholders: no placeholders — translate as-is

## J215
- Context: categories list.
- Candidate: カテゴリを読み込んでいます…
- Placeholders: no placeholders — translate as-is

## J216
- Context: delete confirmation.
- Candidate: カテゴリを削除しますか？
- Placeholders: no placeholders — translate as-is

## J217
- Context: delete confirmation.
- Candidate: %@はすべてのエントリからタグを外されます。エントリは保持されます。シェイクで元に戻せます。
- Placeholders: %@ → e.g. “Gym”

## J218
- Context: delete confirmation.
- Candidate: 削除
- Placeholders: no placeholders — translate as-is

## J219
- Context: error banner.
- Candidate: 同じ名前のカテゴリが既にあります。
- Placeholders: no placeholders — translate as-is

## J220
- Context: error banner.
- Candidate: 他のデバイスで編集されました。最新のバージョンを表示しています。
- Placeholders: no placeholders — translate as-is

## J221
- Context: error banner.
- Candidate: ローカルに保存できませんでした。再試行してください。
- Placeholders: no placeholders — translate as-is

## J222
- Context: category editor.
- Candidate: 新しいカテゴリ
- Placeholders: no placeholders — translate as-is

## J223
- Context: category editor.
- Candidate: カテゴリを編集
- Placeholders: no placeholders — translate as-is

## J224
- Context: category editor.
- Candidate: 名前
- Placeholders: no placeholders — translate as-is

## J225
- Context: category editor.
- Candidate: 例：スポーツ
- Placeholders: no placeholders — translate as-is

## J226
- Context: category editor.
- Candidate: アイコン
- Placeholders: no placeholders — translate as-is

## J227
- Context: category editor.
- Candidate: このアイコンはこのiOSバージョンでは利用できず、タグとして表示されます。
- Placeholders: no placeholders — translate as-is

## J228
- Context: category editor.
- Candidate: 保存
- Placeholders: no placeholders — translate as-is

## J229
- Context: category editor.
- Candidate: キャンセル
- Placeholders: no placeholders — translate as-is

## J230
- Context: category editor.
- Candidate: 閉じる
- Placeholders: no placeholders — translate as-is

## J231
- Context: category editor.
- Candidate: カテゴリを保存
- Placeholders: no placeholders — translate as-is

## J232
- Context: category editor.
- Candidate: カテゴリを削除
- Placeholders: no placeholders — translate as-is

## J233
- Context: category editor.
- Candidate: カテゴリ名を入力してください。
- Placeholders: no placeholders — translate as-is

## J234
- Context: category editor.
- Candidate: 名前は60文字以内にしてください。
- Placeholders: no placeholders — translate as-is

## J235
- Context: icon accessibility label.
- Candidate: 時計
- Placeholders: no placeholders — translate as-is

## J236
- Context: icon accessibility label.
- Candidate: ノートパソコン
- Placeholders: no placeholders — translate as-is

## J237
- Context: icon accessibility label.
- Candidate: ブリーフケース
- Placeholders: no placeholders — translate as-is

## J238
- Context: icon accessibility label.
- Candidate: 本
- Placeholders: no placeholders — translate as-is

## J239
- Context: icon accessibility label.
- Candidate: 鉛筆と定規
- Placeholders: no placeholders — translate as-is

## J240
- Context: icon accessibility label.
- Candidate: 脳
- Placeholders: no placeholders — translate as-is

## J241
- Context: icon accessibility label.
- Candidate: 歩行
- Placeholders: no placeholders — translate as-is

## J242
- Context: icon accessibility label.
- Candidate: ランニング
- Placeholders: no placeholders — translate as-is

## J243
- Context: icon accessibility label.
- Candidate: 筋力トレーニング
- Placeholders: no placeholders — translate as-is

## J244
- Context: icon accessibility label.
- Candidate: ヨガ
- Placeholders: no placeholders — translate as-is

## J245
- Context: icon accessibility label.
- Candidate: サイクリング
- Placeholders: no placeholders — translate as-is

## J246
- Context: icon accessibility label.
- Candidate: 水泳
- Placeholders: no placeholders — translate as-is

## J247
- Context: icon accessibility label.
- Candidate: サッカー
- Placeholders: no placeholders — translate as-is

## J248
- Context: icon accessibility label.
- Candidate: バスケットボール
- Placeholders: no placeholders — translate as-is

## J249
- Context: icon accessibility label.
- Candidate: テニス
- Placeholders: no placeholders — translate as-is

## J250
- Context: icon accessibility label.
- Candidate: 体操
- Placeholders: no placeholders — translate as-is

## J251
- Context: icon accessibility label.
- Candidate: 心と体
- Placeholders: no placeholders — translate as-is

## J252
- Context: icon accessibility label.
- Candidate: 体幹トレーニング
- Placeholders: no placeholders — translate as-is

## J253
- Context: icon accessibility label.
- Candidate: ダンベル
- Placeholders: no placeholders — translate as-is

## J254
- Context: icon accessibility label.
- Candidate: 自転車
- Placeholders: no placeholders — translate as-is

## J255
- Context: icon accessibility label.
- Candidate: 書籍
- Placeholders: no placeholders — translate as-is

## J256
- Context: icon accessibility label.
- Candidate: 卒業帽
- Placeholders: no placeholders — translate as-is

## J257
- Context: icon accessibility label.
- Candidate: デスクトップパソコン
- Placeholders: no placeholders — translate as-is

## J258
- Context: icon accessibility label.
- Candidate: キーボード
- Placeholders: no placeholders — translate as-is

## J259
- Context: icon accessibility label.
- Candidate: ゲームコントローラー
- Placeholders: no placeholders — translate as-is

## J260
- Context: icon accessibility label.
- Candidate: フォークとナイフ
- Placeholders: no placeholders — translate as-is

## J261
- Context: icon accessibility label.
- Candidate: カップとソーサー
- Placeholders: no placeholders — translate as-is

## J262
- Context: icon accessibility label.
- Candidate: ニンジン
- Placeholders: no placeholders — translate as-is

## J263
- Context: icon accessibility label.
- Candidate: ベッド
- Placeholders: no placeholders — translate as-is

## J264
- Context: icon accessibility label.
- Candidate: 月と星
- Placeholders: no placeholders — translate as-is

## J265
- Context: icon accessibility label.
- Candidate: 眠りの月
- Placeholders: no placeholders — translate as-is

## J266
- Context: icon accessibility label.
- Candidate: 映画
- Placeholders: no placeholders — translate as-is

## J267
- Context: icon accessibility label.
- Candidate: 音符
- Placeholders: no placeholders — translate as-is

## J268
- Context: icon accessibility label.
- Candidate: ギター
- Placeholders: no placeholders — translate as-is

## J269
- Context: icon accessibility label.
- Candidate: カメラ
- Placeholders: no placeholders — translate as-is

## J270
- Context: icon accessibility label.
- Candidate: テレビ
- Placeholders: no placeholders — translate as-is

## J271
- Context: icon accessibility label.
- Candidate: メロディー
- Placeholders: no placeholders — translate as-is

## J272
- Context: icon accessibility label.
- Candidate: 絵筆
- Placeholders: no placeholders — translate as-is

## J273
- Context: icon accessibility label.
- Candidate: 家
- Placeholders: no placeholders — translate as-is

## J274
- Context: icon accessibility label.
- Candidate: 車
- Placeholders: no placeholders — translate as-is

## J275
- Context: icon accessibility label.
- Candidate: 飛行機
- Placeholders: no placeholders — translate as-is

## J276
- Context: icon accessibility label.
- Candidate: ショッピングカート
- Placeholders: no placeholders — translate as-is

## J277
- Context: icon accessibility label.
- Candidate: 電話
- Placeholders: no placeholders — translate as-is

## J278
- Context: icon accessibility label.
- Candidate: ハンマー
- Placeholders: no placeholders — translate as-is

## J279
- Context: icon accessibility label.
- Candidate: ハート
- Placeholders: no placeholders — translate as-is

## J280
- Context: icon accessibility label.
- Candidate: 葉
- Placeholders: no placeholders — translate as-is

## J281
- Context: icon accessibility label.
- Candidate: キラキラ
- Placeholders: no placeholders — translate as-is

## J282
- Context: icon accessibility label.
- Candidate: 足跡
- Placeholders: no placeholders — translate as-is

## J283
- Context: icon accessibility label.
- Candidate: 犬
- Placeholders: no placeholders — translate as-is

## J284
- Context: icon accessibility label.
- Candidate: 猫
- Placeholders: no placeholders — translate as-is

## J285
- Context: icon accessibility label.
- Candidate: 魚
- Placeholders: no placeholders — translate as-is

## J286
- Context: icon accessibility label.
- Candidate: 鳥
- Placeholders: no placeholders — translate as-is

## J287
- Context: icon accessibility label.
- Candidate: 洗濯機
- Placeholders: no placeholders — translate as-is

## J288
- Context: icon accessibility label.
- Candidate: 乾燥機
- Placeholders: no placeholders — translate as-is

## J289
- Context: icon accessibility label.
- Candidate: 食洗機
- Placeholders: no placeholders — translate as-is

## J290
- Context: icon accessibility label.
- Candidate: 冷蔵庫
- Placeholders: no placeholders — translate as-is

## J291
- Context: icon accessibility label.
- Candidate: ソファ
- Placeholders: no placeholders — translate as-is

## J292
- Context: icon accessibility label.
- Candidate: シャワー
- Placeholders: no placeholders — translate as-is

## J293
- Context: icon accessibility label.
- Candidate: テーブルランプ
- Placeholders: no placeholders — translate as-is

## J294
- Context: icon accessibility label.
- Candidate: 人々
- Placeholders: no placeholders — translate as-is

## J295
- Context: icon accessibility label.
- Candidate: 家族
- Placeholders: no placeholders — translate as-is

## J296
- Context: icon accessibility label.
- Candidate: ベビーカー
- Placeholders: no placeholders — translate as-is

## J297
- Context: icon accessibility label.
- Candidate: テディベア
- Placeholders: no placeholders — translate as-is

## J298
- Context: icon accessibility label.
- Candidate: 聴診器
- Placeholders: no placeholders — translate as-is

## J299
- Context: icon accessibility label.
- Candidate: 薬
- Placeholders: no placeholders — translate as-is

## J300
- Context: icon accessibility label.
- Candidate: タグ
- Placeholders: no placeholders — translate as-is

## J301
- Context: day planner.
- Candidate: マイデイ
- Placeholders: no placeholders — translate as-is

## J302
- Context: day planner.
- Candidate: %1$d／%2$d件完了
- Placeholders: %1$d → e.g. 2; %2$d → e.g. 5

## J303
- Context: day planner.
- Candidate: タスクはまだありません。下から追加してください。
- Placeholders: no placeholders — translate as-is

## J304
- Context: day planner.
- Candidate: 進行中
- Placeholders: no placeholders — translate as-is

## J305
- Context: day planner.
- Candidate: タスクを追加
- Placeholders: no placeholders — translate as-is

## J306
- Context: day planner.
- Candidate: 新しいタスク
- Placeholders: no placeholders — translate as-is

## J307
- Context: day planner.
- Candidate: 追加
- Placeholders: no placeholders — translate as-is

## J308
- Context: day planner.
- Candidate: タスクを編集
- Placeholders: no placeholders — translate as-is

## J309
- Context: day planner.
- Candidate: 保存
- Placeholders: no placeholders — translate as-is

## J310
- Context: day planner.
- Candidate: 完了にする
- Placeholders: no placeholders — translate as-is

## J311
- Context: day planner.
- Candidate: 再開する
- Placeholders: no placeholders — translate as-is

## J312
- Context: day planner.
- Candidate: 一致なし
- Placeholders: no placeholders — translate as-is

## J313
- Context: day planner.
- Candidate: 並べ替え
- Placeholders: no placeholders — translate as-is

## J314
- Context: day planner.
- Candidate: 先にタイマーを停止してください。
- Placeholders: no placeholders — translate as-is

## J315
- Context: day planner.
- Candidate: 名前が長すぎます（最大%lld文字）。
- Placeholders: %lld → e.g. 120

## J316
- Context: day planner.
- Candidate: 実行中のタスクは削除できません
- Placeholders: no placeholders — translate as-is

## J317
- Context: search result count phrase.
- Candidate: %d件が一致
- Placeholders: %d → e.g. 3 (renders inside the count · duration pattern; preserve %d verbatim)
