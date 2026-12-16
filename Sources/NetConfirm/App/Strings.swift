// 界面文案。每行顺序：en, zh-Hans, zh-Hant, ja, ko, fr, de, pt-BR, es（与 AppLanguage.allCases 一致）
// 占位符用 %@ 或 %1$@ / %2$@；`NetConfirm --self-test` 会检查每条都有 9 种语言且占位符一致。

enum Strings {
    static let table: [String: [String]] = [
        // MARK: 状态
        "status.unreachable": ["Can't reach lookup site", "无法访问检测站点", "無法連線至檢測網站", "検出サイトに接続できません", "확인 사이트에 연결할 수 없음", "Site de vérification injoignable", "Prüfseite nicht erreichbar", "Não foi possível acessar o site de verificação", "No se puede acceder al sitio de comprobación"],
        "status.notConfigured": ["No expected IP set", "未设置预期 IP", "未設定預期 IP", "想定 IP が未設定", "예상 IP 미설정", "Aucune IP attendue", "Keine erwartete IP festgelegt", "Nenhum IP esperado definido", "No hay IP esperada"],
        "status.ok": ["As expected", "符合预期", "符合預期", "想定どおり", "예상과 일치", "Conforme", "Wie erwartet", "Conforme o esperado", "Como se esperaba"],
        "status.bad": ["Not as expected", "不符合预期", "不符合預期", "想定と異なる", "예상과 다름", "Non conforme", "Nicht wie erwartet", "Diferente do esperado", "No coincide"],

        // MARK: 检测协议
        "mode.v4Only": ["IPv4 only", "仅 IPv4", "僅 IPv4", "IPv4 のみ", "IPv4만", "IPv4 uniquement", "Nur IPv4", "Somente IPv4", "Solo IPv4"],
        "mode.v6Only": ["IPv6 only", "仅 IPv6", "僅 IPv6", "IPv6 のみ", "IPv6만", "IPv6 uniquement", "Nur IPv6", "Somente IPv6", "Solo IPv6"],
        "mode.both": ["IPv4 + IPv6", "IPv4 + IPv6", "IPv4 + IPv6", "IPv4 + IPv6", "IPv4 + IPv6", "IPv4 + IPv6", "IPv4 + IPv6", "IPv4 + IPv6", "IPv4 + IPv6"],

        // MARK: 单位
        "unit.seconds": ["%@ s", "%@ 秒", "%@ 秒", "%@ 秒", "%@초", "%@ s", "%@ Sek.", "%@ s", "%@ s"],
        "unit.minutes": ["%@ min", "%@ 分钟", "%@ 分鐘", "%@ 分", "%@분", "%@ min", "%@ Min.", "%@ min", "%@ min"],

        // MARK: 通知
        "notify.recovered": ["✅ Your IP is back to normal", "✅ 网络 IP 已恢复正常", "✅ 網路 IP 已恢復正常", "✅ IP が正常に戻りました", "✅ IP가 정상으로 돌아왔습니다", "✅ Votre IP est revenue à la normale", "✅ Deine IP ist wieder wie erwartet", "✅ Seu IP voltou ao normal", "✅ Tu IP volvió a la normalidad"],
        "notify.bad": ["⚠️ Your IP isn't what you expect", "⚠️ 网络 IP 不符合预期", "⚠️ 網路 IP 不符合預期", "⚠️ IP が想定と異なります", "⚠️ IP가 예상과 다릅니다", "⚠️ Votre IP n'est pas celle attendue", "⚠️ Deine IP ist nicht die erwartete", "⚠️ Seu IP não é o esperado", "⚠️ Tu IP no es la esperada"],
        "activity.reason": ["Checking your public IP on a schedule", "定时检测出口 IP", "定時檢測對外 IP", "パブリック IP を定期的に確認しています", "공인 IP를 주기적으로 확인하는 중", "Vérification régulière de votre IP publique", "Regelmäßige Prüfung deiner öffentlichen IP", "Verificando seu IP público periodicamente", "Comprobando tu IP pública periódicamente"],

        // MARK: 应用主菜单
        "mainmenu.closeWindow": ["Close Window", "关闭窗口", "關閉視窗", "ウインドウを閉じる", "윈도우 닫기", "Fermer la fenêtre", "Fenster schließen", "Fechar Janela", "Cerrar ventana"],
        "mainmenu.quit": ["Quit NetConfirm", "退出 NetConfirm", "結束 NetConfirm", "NetConfirm を終了", "NetConfirm 종료", "Quitter NetConfirm", "NetConfirm beenden", "Encerrar NetConfirm", "Salir de NetConfirm"],
        "mainmenu.edit": ["Edit", "编辑", "編輯", "編集", "편집", "Édition", "Bearbeiten", "Editar", "Edición"],
        "mainmenu.undo": ["Undo", "撤销", "還原", "取り消す", "실행 취소", "Annuler", "Widerrufen", "Desfazer", "Deshacer"],
        "mainmenu.redo": ["Redo", "重做", "重做", "やり直す", "실행 복귀", "Rétablir", "Wiederholen", "Refazer", "Rehacer"],
        "mainmenu.cut": ["Cut", "剪切", "剪下", "カット", "오려두기", "Couper", "Ausschneiden", "Recortar", "Cortar"],
        "mainmenu.copy": ["Copy", "复制", "拷貝", "コピー", "복사하기", "Copier", "Kopieren", "Copiar", "Copiar"],
        "mainmenu.paste": ["Paste", "粘贴", "貼上", "ペースト", "붙여넣기", "Coller", "Einsetzen", "Colar", "Pegar"],
        "mainmenu.selectAll": ["Select All", "全选", "全選", "すべてを選択", "전체 선택", "Tout sélectionner", "Alles auswählen", "Selecionar Tudo", "Seleccionar todo"],

        // MARK: 云端（团队版）
        "cloud.removed": ["This Mac was removed from the team. Pair it again to keep syncing.", "这台 Mac 已从团队中移除，请重新绑定", "這台 Mac 已從團隊中移除，請重新綁定", "この Mac はチームから削除されました。もう一度ペアリングしてください", "이 Mac이 팀에서 제거되었습니다. 다시 연결해 주세요", "Ce Mac a été retiré de l'équipe. Associez-le de nouveau.", "Dieser Mac wurde aus dem Team entfernt. Bitte erneut koppeln.", "Este Mac foi removido da equipe. Pareie-o novamente.", "Este Mac se eliminó del equipo. Vuelve a vincularlo."],
        "cloud.invalidCode": ["The pairing code is invalid or expired. Create a new one in the dashboard.", "配对码无效或已过期，请在看板重新生成", "配對碼無效或已過期，請在儀表板重新產生", "ペアリングコードが無効か期限切れです。ダッシュボードで新しく作成してください", "연결 코드가 잘못되었거나 만료되었습니다. 대시보드에서 새로 만드세요", "Code d'association invalide ou expiré. Créez-en un nouveau dans le tableau de bord.", "Der Kopplungscode ist ungültig oder abgelaufen. Erstelle im Dashboard einen neuen.", "Código de pareamento inválido ou expirado. Gere um novo no painel.", "El código de vinculación no es válido o caducó. Crea uno nuevo en el panel."],
        "cloud.deviceLimit": ["The team has reached its device limit.", "团队设备数已达上限", "團隊裝置數已達上限", "チームのデバイス数が上限に達しています", "팀의 기기 수가 한도에 도달했습니다", "L'équipe a atteint sa limite d'appareils.", "Das Team hat die maximale Geräteanzahl erreicht.", "A equipe atingiu o limite de dispositivos.", "El equipo alcanzó su límite de dispositivos."],
        "cloud.serverError": ["Server error: %@", "云端返回错误：%@", "雲端回傳錯誤：%@", "サーバーエラー：%@", "서버 오류: %@", "Erreur du serveur : %@", "Serverfehler: %@", "Erro do servidor: %@", "Error del servidor: %@"],
        "cloud.cannotConnect": ["Can't connect to the cloud service: %@", "无法连接云端：%@", "無法連線至雲端：%@", "クラウドに接続できません：%@", "클라우드에 연결할 수 없음: %@", "Connexion au service impossible : %@", "Keine Verbindung zum Cloud-Dienst: %@", "Não foi possível conectar ao serviço: %@", "No se puede conectar al servicio: %@"],

        // MARK: 检测错误
        "check.unknownError": ["Unknown error", "未知错误", "未知錯誤", "不明なエラー", "알 수 없는 오류", "Erreur inconnue", "Unbekannter Fehler", "Erro desconhecido", "Error desconocido"],
        "check.unsupported": ["%1$@ doesn't support %2$@", "%1$@ 不支持 %2$@", "%1$@ 不支援 %2$@", "%1$@ は %2$@ に対応していません", "%1$@은(는) %2$@을(를) 지원하지 않습니다", "%1$@ ne prend pas en charge %2$@", "%1$@ unterstützt kein %2$@", "%1$@ não oferece suporte a %2$@", "%1$@ no admite %2$@"],
        "check.http": ["%1$@ returned HTTP %2$@", "%1$@ 返回 HTTP %2$@", "%1$@ 回傳 HTTP %2$@", "%1$@ が HTTP %2$@ を返しました", "%1$@이(가) HTTP %2$@을(를) 반환했습니다", "%1$@ a renvoyé HTTP %2$@", "%1$@ hat HTTP %2$@ zurückgegeben", "%1$@ retornou HTTP %2$@", "%1$@ devolvió HTTP %2$@"],
        "check.notAddress": ["%1$@ didn't return an %2$@ address", "%1$@ 返回内容不是 %2$@ 地址", "%1$@ 回傳的不是 %2$@ 位址", "%1$@ の応答は %2$@ アドレスではありません", "%1$@의 응답이 %2$@ 주소가 아닙니다", "%1$@ n'a pas renvoyé d'adresse %2$@", "%1$@ hat keine %2$@-Adresse zurückgegeben", "%1$@ não retornou um endereço %2$@", "%1$@ no devolvió una dirección %2$@"],

        // MARK: 查询站点说明
        "provider.default": ["default", "默认", "預設", "デフォルト", "기본값", "par défaut", "Standard", "padrão", "predeterminado"],
        "provider.ipify": ["open source, long-running", "开源，老牌", "開源，老牌", "オープンソース・老舗", "오픈소스, 오래된 서비스", "open source, ancien", "Open Source, bewährt", "código aberto, consolidado", "código abierto, veterano"],
        "provider.icanhazip": ["run by Cloudflare", "Cloudflare 运营", "Cloudflare 營運", "Cloudflare が運営", "Cloudflare 운영", "géré par Cloudflare", "betrieben von Cloudflare", "mantido pela Cloudflare", "operado por Cloudflare"],
        "provider.dnspod": ["Tencent Cloud, mainland China", "腾讯云，国内站点", "騰訊雲，中國大陸網站", "Tencent Cloud・中国本土", "Tencent Cloud, 중국 본토", "Tencent Cloud, Chine continentale", "Tencent Cloud, Festlandchina", "Tencent Cloud, China continental", "Tencent Cloud, China continental"],

        // MARK: 菜单栏
        "tip.unreachable": ["Network down: can't reach the IP lookup site", "网络不通：无法访问 IP 检测站点", "網路不通：無法連線至 IP 檢測網站", "ネットワーク障害：IP 検出サイトに接続できません", "네트워크 끊김: IP 확인 사이트에 연결할 수 없음", "Réseau indisponible : site de vérification injoignable", "Netzwerk getrennt: IP-Prüfseite nicht erreichbar", "Sem rede: não foi possível acessar o site de verificação de IP", "Sin red: no se puede acceder al sitio de comprobación de IP"],
        "menu.checking": ["Checking…", "正在检测…", "正在檢測…", "確認中…", "확인 중…", "Vérification…", "Wird geprüft …", "Verificando…", "Comprobando…"],
        "menu.unreachable": ["⚠︎ Network down. Retrying within %@, and right away when the network is back", "⚠︎ 网络不通，%@内自动重试；网络恢复时会立即重测", "⚠︎ 網路不通，%@內自動重試；網路恢復時會立即重新檢測", "⚠︎ ネットワーク障害。%@以内に再試行し、復旧したらすぐに再確認します", "⚠︎ 네트워크 끊김. %@ 이내에 다시 시도하며, 복구되면 바로 다시 확인합니다", "⚠︎ Réseau indisponible. Nouvel essai dans %@, et dès que le réseau revient", "⚠︎ Netzwerk getrennt. Neuer Versuch in %@ und sofort, wenn es wieder da ist", "⚠︎ Sem rede. Nova tentativa em %@ e assim que a rede voltar", "⚠︎ Sin red. Se reintenta en %@ y en cuanto vuelva la red"],
        "menu.clickToCopy": ["Click to copy the IP", "点击复制 IP", "按一下拷貝 IP", "クリックして IP をコピー", "클릭하여 IP 복사", "Cliquer pour copier l'IP", "Klicken, um die IP zu kopieren", "Clique para copiar o IP", "Haz clic para copiar la IP"],
        "menu.reason": ["Reason: %@", "原因：%@", "原因：%@", "原因：%@", "원인: %@", "Raison : %@", "Grund: %@", "Motivo: %@", "Motivo: %@"],
        "menu.lastCheck": ["Last check: %1$@ (%2$@)", "上次检测：%1$@（%2$@）", "上次檢測：%1$@（%2$@）", "前回の確認：%1$@（%2$@）", "마지막 확인: %1$@ (%2$@)", "Dernière vérification : %1$@ (%2$@)", "Letzte Prüfung: %1$@ (%2$@)", "Última verificação: %1$@ (%2$@)", "Última comprobación: %1$@ (%2$@)"],
        "menu.notChecked": ["Not checked yet", "尚未检测", "尚未檢測", "まだ確認していません", "아직 확인하지 않음", "Pas encore vérifié", "Noch nicht geprüft", "Ainda não verificado", "Aún no se ha comprobado"],
        "menu.nextCheck": ["Next check: %1$@ (every %2$@)", "下次检测：%1$@（每 %2$@）", "下次檢測：%1$@（每 %2$@）", "次回の確認：%1$@（%2$@ごと）", "다음 확인: %1$@ (%2$@마다)", "Prochaine vérification : %1$@ (toutes les %2$@)", "Nächste Prüfung: %1$@ (alle %2$@)", "Próxima verificação: %1$@ (a cada %2$@)", "Próxima comprobación: %1$@ (cada %2$@)"],
        "menu.checkNow": ["Check Now", "立即检测", "立即檢測", "今すぐ確認", "지금 확인", "Vérifier maintenant", "Jetzt prüfen", "Verificar Agora", "Comprobar ahora"],
        "menu.useAsExpected": ["Set %1$@ as Expected %2$@", "将 %1$@ 设为预期 %2$@", "將 %1$@ 設為預期 %2$@", "%1$@ を想定 %2$@ に設定", "%1$@을(를) 예상 %2$@(으)로 설정", "Définir %1$@ comme %2$@ attendue", "%1$@ als erwartete %2$@ festlegen", "Definir %1$@ como %2$@ esperado", "Usar %1$@ como %2$@ esperada"],
        "menu.history": ["Recent Checks", "最近检测记录", "最近檢測紀錄", "最近の確認履歴", "최근 확인 기록", "Vérifications récentes", "Letzte Prüfungen", "Verificações Recentes", "Comprobaciones recientes"],
        "menu.noHistory": ["No checks yet", "暂无记录", "尚無紀錄", "履歴はありません", "기록 없음", "Aucune vérification", "Noch keine Prüfungen", "Nenhuma verificação", "Sin comprobaciones"],
        "menu.historyUnreachable": ["%@ network down", "%@ 网络不通", "%@ 網路不通", "%@ ネットワーク障害", "%@ 네트워크 끊김", "%@ réseau indisponible", "%@ Netzwerk getrennt", "%@ sem rede", "%@ sin red"],
        "menu.openDashboard": ["Open Team Dashboard (%@)", "打开团队看板（%@）", "開啟團隊儀表板（%@）", "チームダッシュボードを開く（%@）", "팀 대시보드 열기 (%@)", "Ouvrir le tableau de bord de l'équipe (%@)", "Team-Dashboard öffnen (%@)", "Abrir Painel da Equipe (%@)", "Abrir panel del equipo (%@)"],
        "menu.syncFailed": ["Cloud sync failed: %@", "云端同步失败：%@", "雲端同步失敗：%@", "クラウド同期に失敗：%@", "클라우드 동기화 실패: %@", "Échec de la synchronisation : %@", "Cloud-Synchronisierung fehlgeschlagen: %@", "Falha na sincronização: %@", "Falló la sincronización: %@"],
        "menu.teamPlan": ["Team Plan: Dashboard and Alerts for Multiple Macs…", "团队版：多台设备看板与告警…", "團隊版：多台裝置儀表板與警報…", "チームプラン：複数の Mac のダッシュボードと通知…", "팀 플랜: 여러 Mac의 대시보드와 알림…", "Offre Équipe : tableau de bord et alertes pour plusieurs Mac…", "Team-Plan: Dashboard und Alarme für mehrere Macs …", "Plano Equipe: painel e alertas para vários Macs…", "Plan Equipo: panel y alertas para varios Mac…"],
        "menu.settings": ["Settings…", "设置…", "設定…", "設定…", "설정…", "Réglages…", "Einstellungen …", "Ajustes…", "Ajustes…"],

        // MARK: 设置
        "settings.title": ["NetConfirm Settings", "NetConfirm 设置", "NetConfirm 設定", "NetConfirm 設定", "NetConfirm 설정", "Réglages de NetConfirm", "NetConfirm-Einstellungen", "Ajustes do NetConfirm", "Ajustes de NetConfirm"],
        "settings.checking": ["Checking", "检测", "檢測", "確認", "확인", "Vérification", "Prüfung", "Verificação", "Comprobación"],
        "settings.protocol": ["Protocol", "检测协议", "檢測協定", "プロトコル", "프로토콜", "Protocole", "Protokoll", "Protocolo", "Protocolo"],
        "settings.interval": ["Check every", "检测间隔", "檢測間隔", "確認間隔", "확인 간격", "Vérifier toutes les", "Prüfen alle", "Verificar a cada", "Comprobar cada"],
        "settings.minutes": ["minutes", "分钟", "分鐘", "分", "분", "minutes", "Minuten", "minutos", "minutos"],
        "settings.retry": ["Retry when the network is down", "网络不通时重试间隔", "網路不通時重試間隔", "ネットワーク障害時の再試行間隔", "네트워크 끊김 시 재시도 간격", "Réessayer en cas de coupure", "Erneut versuchen bei Netzausfall", "Tentar de novo sem rede", "Reintentar sin red"],
        "settings.site": ["%@ lookup site", "%@ 查询站点", "%@ 查詢網站", "%@ 検出サイト", "%@ 확인 사이트", "Site de vérification %@", "%@-Prüfseite", "Site de verificação %@", "Sitio de comprobación %@"],
        "settings.fallback": ["If the chosen site fails, try other sites", "所选站点访问失败时，自动改用其他站点", "所選網站連線失敗時，自動改用其他網站", "選んだサイトに接続できないときは他のサイトを使う", "선택한 사이트에 연결할 수 없으면 다른 사이트 사용", "Si le site choisi échoue, essayer les autres", "Wenn die gewählte Seite ausfällt, andere verwenden", "Se o site escolhido falhar, usar outros", "Si el sitio elegido falla, usar otros"],
        "settings.sites": ["Lookup Sites", "查询站点", "查詢網站", "検出サイト", "확인 사이트", "Sites de vérification", "Prüfseiten", "Sites de verificação", "Sitios de comprobación"],
        "settings.sitesFooter": [
            "With a rule-based proxy, different sites can go through different routes and see different exit IPs. Pick the site you normally check with. That's also why falling back to other sites is off by default: it avoids false alarms.",
            "使用代理分流（规则模式）时，不同站点可能走不同线路、看到不同的出口 IP。请选择和你平时确认用的网站一致的站点；也因此“自动改用其他站点”默认关闭，避免换站后误报。",
            "使用代理分流（規則模式）時，不同網站可能走不同線路、看到不同的對外 IP。請選擇和你平時確認用的網站一致的網站；也因此「自動改用其他網站」預設關閉，避免換站後誤報。",
            "ルールベースのプロキシでは、サイトごとに経路が異なり、見える出口 IP も変わることがあります。普段確認に使っているサイトを選んでください。誤検知を避けるため、「他のサイトを使う」は初期設定でオフです。",
            "규칙 기반 프록시를 쓰면 사이트마다 경로가 달라 보이는 출구 IP도 다를 수 있습니다. 평소 확인하던 사이트를 선택하세요. 오탐을 막기 위해 '다른 사이트 사용'은 기본적으로 꺼져 있습니다.",
            "Avec un proxy à règles, chaque site peut passer par une route différente et voir une autre IP de sortie. Choisissez le site que vous utilisez d'habitude. C'est aussi pourquoi le repli vers d'autres sites est désactivé par défaut : il évite les fausses alertes.",
            "Mit einem regelbasierten Proxy können verschiedene Seiten über unterschiedliche Wege laufen und andere Ausgangs-IPs sehen. Wähle die Seite, mit der du sonst prüfst. Deshalb ist das Ausweichen auf andere Seiten standardmäßig aus: So gibt es keine Fehlalarme.",
            "Com um proxy por regras, cada site pode passar por uma rota diferente e ver outro IP de saída. Escolha o site que você costuma usar. Por isso usar outros sites vem desativado por padrão: evita alarmes falsos.",
            "Con un proxy por reglas, cada sitio puede ir por una ruta distinta y ver otra IP de salida. Elige el sitio que usas normalmente. Por eso usar otros sitios está desactivado de forma predeterminada: evita falsas alarmas."
        ],
        "settings.expected": ["Expected IPs", "预期 IP", "預期 IP", "想定 IP", "예상 IP", "IP attendues", "Erwartete IPs", "IPs esperados", "IP esperadas"],
        "settings.expectedFooter": [
            "One per line. Single IPs or ranges (e.g. 203.0.113.0/24); any match counts. Text after # is a comment. Icon: 🟢 everything as expected · 🔴 an IP isn't as expected · gray means the lookup site can't be reached; it checks again once the network is back.",
            "每行一个，支持单个 IP 或网段（如 203.0.113.0/24），任意一条匹配即算符合；# 之后为注释。图标：🟢 全部符合预期；🔴 IP 不符合预期；灰色为网络不通（访问不到检测站点），恢复后自动重新检测。",
            "每行一個，支援單一 IP 或網段（如 203.0.113.0/24），任一條相符即算符合；# 之後為註解。圖示：🟢 全部符合預期；🔴 IP 不符合預期；灰色為網路不通（無法連線至檢測網站），恢復後自動重新檢測。",
            "1 行に 1 つ。単一の IP または範囲（例：203.0.113.0/24）を指定でき、どれか 1 つに一致すれば OK です。# 以降はコメントです。アイコン：🟢 すべて想定どおり・🔴 IP が想定と異なる・グレーは検出サイトに接続できない状態で、復旧後に自動で再確認します。",
            "한 줄에 하나씩. 단일 IP 또는 범위(예: 203.0.113.0/24)를 쓸 수 있으며 하나라도 맞으면 일치입니다. # 뒤는 주석입니다. 아이콘: 🟢 모두 예상과 일치 · 🔴 IP가 예상과 다름 · 회색은 확인 사이트에 연결할 수 없는 상태이며, 복구되면 자동으로 다시 확인합니다.",
            "Une par ligne. IP seules ou plages (ex. 203.0.113.0/24) ; une seule correspondance suffit. Le texte après # est un commentaire. Icône : 🟢 tout est conforme · 🔴 une IP n'est pas conforme · gris : site de vérification injoignable, nouvelle vérification dès le retour du réseau.",
            "Eine pro Zeile. Einzelne IPs oder Bereiche (z. B. 203.0.113.0/24); ein Treffer genügt. Text nach # ist ein Kommentar. Symbol: 🟢 alles wie erwartet · 🔴 eine IP weicht ab · grau: Prüfseite nicht erreichbar, erneute Prüfung, sobald das Netz zurück ist.",
            "Um por linha. IPs únicos ou faixas (ex.: 203.0.113.0/24); basta uma correspondência. Texto após # é comentário. Ícone: 🟢 tudo conforme · 🔴 um IP diferente do esperado · cinza: site de verificação inacessível; verifica de novo quando a rede voltar.",
            "Una por línea. IP sueltas o rangos (p. ej. 203.0.113.0/24); basta con que coincida una. El texto tras # es un comentario. Icono: 🟢 todo como se esperaba · 🔴 una IP no coincide · gris: no se puede acceder al sitio de comprobación; se vuelve a comprobar cuando vuelve la red."
        ],
        "settings.team": ["Team Plan (Cloud)", "团队版（云端）", "團隊版（雲端）", "チームプラン（クラウド）", "팀 플랜 (클라우드)", "Offre Équipe (cloud)", "Team-Plan (Cloud)", "Plano Equipe (nuvem)", "Plan Equipo (nube)"],
        "settings.teamFooter": [
            "Add several Macs to one team to see them on a web dashboard and get alerts in Slack, Teams, Discord, WeCom, Feishu, DingTalk, email and more when an IP is wrong, two devices share an IP, or a device goes offline. Free during the beta. Only the exit IP and check status are uploaded.",
            "把多台 Mac 加入同一个团队：在网页看板集中查看状态，IP 不对、IP 冲突或设备离线时推送到企业微信、飞书、钉钉、Slack、邮件等。公测期间免费。只上传出口 IP 和检测状态。",
            "把多台 Mac 加入同一個團隊：在網頁儀表板集中查看狀態，IP 不對、IP 衝突或裝置離線時推送到 Slack、Teams、Discord、企業微信、飛書、釘釘、電子郵件等。公測期間免費。只上傳對外 IP 和檢測狀態。",
            "複数の Mac を 1 つのチームにまとめ、Web ダッシュボードで状態を確認できます。IP が違う、IP が重複している、デバイスがオフラインになったときは Slack、Teams、Discord、メールなどに通知します。ベータ期間中は無料。アップロードされるのは出口 IP と確認結果だけです。",
            "여러 Mac을 하나의 팀에 추가해 웹 대시보드에서 상태를 확인하고, IP가 다르거나 IP가 겹치거나 기기가 오프라인이 되면 Slack, Teams, Discord, 이메일 등으로 알림을 받습니다. 베타 기간 무료. 출구 IP와 확인 상태만 업로드됩니다.",
            "Regroupez plusieurs Mac dans une équipe pour les suivre sur un tableau de bord web et recevoir des alertes dans Slack, Teams, Discord, par e-mail, etc. quand une IP est incorrecte, partagée par deux appareils ou qu'un appareil est hors ligne. Gratuit pendant la bêta. Seuls l'IP de sortie et l'état de la vérification sont envoyés.",
            "Füge mehrere Macs zu einem Team hinzu, sieh sie in einem Web-Dashboard und erhalte Alarme in Slack, Teams, Discord, per E-Mail und mehr, wenn eine IP falsch ist, zwei Geräte dieselbe IP haben oder ein Gerät offline geht. Während der Beta kostenlos. Hochgeladen werden nur die Ausgangs-IP und der Prüfstatus.",
            "Adicione vários Macs a uma equipe para vê-los em um painel web e receber alertas no Slack, Teams, Discord, e-mail e outros quando um IP estiver errado, dois dispositivos compartilharem um IP ou um dispositivo ficar offline. Grátis durante o beta. Só o IP de saída e o status da verificação são enviados.",
            "Añade varios Mac a un equipo para verlos en un panel web y recibir alertas en Slack, Teams, Discord, correo y más cuando una IP es incorrecta, dos dispositivos comparten IP o un dispositivo se desconecta. Gratis durante la beta. Solo se envían la IP de salida y el estado de la comprobación."
        ],
        "settings.other": ["Other", "其他", "其他", "その他", "기타", "Autres", "Sonstiges", "Outros", "Otros"],
        "settings.notify": ["Notify when the status changes", "状态变化时发送通知", "狀態改變時傳送通知", "状態が変わったら通知する", "상태가 바뀌면 알림", "Notifier quand l'état change", "Bei Statusänderung benachrichtigen", "Notificar quando o status mudar", "Avisar cuando cambie el estado"],
        "settings.launchAtLogin": ["Open at login", "登录时自动启动", "登入時自動開啟", "ログイン時に開く", "로그인 시 열기", "Ouvrir à l'ouverture de session", "Beim Anmelden öffnen", "Abrir ao iniciar sessão", "Abrir al iniciar sesión"],
        "settings.language": ["Language", "语言", "語言", "言語", "언어", "Langue", "Sprache", "Idioma", "Idioma"],
        "settings.languageSystem": ["System default", "跟随系统", "跟隨系統", "システムに合わせる", "시스템 설정 따르기", "Langue du système", "Systemsprache", "Padrão do sistema", "Idioma del sistema"],
        "settings.testing": ["Testing…", "测试中…", "測試中…", "テスト中…", "테스트 중…", "Test en cours…", "Wird getestet …", "Testando…", "Probando…"],
        "settings.testAll": ["Test All Sites", "测试全部站点", "測試全部網站", "すべてのサイトをテスト", "모든 사이트 테스트", "Tester tous les sites", "Alle Seiten testen", "Testar Todos os Sites", "Probar todos los sitios"],
        "settings.testFailed": ["Failed", "访问失败", "連線失敗", "失敗", "실패", "Échec", "Fehlgeschlagen", "Falhou", "Falló"],
        "settings.expectedFamily": ["Expected %@", "预期 %@", "預期 %@", "想定 %@", "예상 %@", "%@ attendue", "Erwartete %@", "%@ esperado", "%@ esperada"],
        "settings.notEnabled": ["(not checked)", "（未启用检测）", "（未啟用檢測）", "（確認しない）", "(확인 안 함)", "(non vérifiée)", "(wird nicht geprüft)", "(não verificado)", "(no se comprueba)"],
        "settings.exampleV4": ["e.g. 203.0.113.25", "例如 203.0.113.25", "例如 203.0.113.25", "例：203.0.113.25", "예: 203.0.113.25", "ex. 203.0.113.25", "z. B. 203.0.113.25", "ex.: 203.0.113.25", "p. ej. 203.0.113.25"],
        "settings.exampleV6": ["e.g. 2001:db8::1", "例如 2001:db8::1", "例如 2001:db8::1", "例：2001:db8::1", "예: 2001:db8::1", "ex. 2001:db8::1", "z. B. 2001:db8::1", "ex.: 2001:db8::1", "p. ej. 2001:db8::1"],
        "settings.invalid": ["Not a valid %1$@: %2$@", "无法识别为 %1$@：%2$@", "無法識別為 %1$@：%2$@", "%1$@ として認識できません：%2$@", "올바른 %1$@이(가) 아님: %2$@", "%1$@ non valide : %2$@", "Keine gültige %1$@: %2$@", "%1$@ inválido: %2$@", "%1$@ no válida: %2$@"],
        "settings.current": ["Currently detected: %@", "当前检测到：%@", "目前檢測到：%@", "現在の IP：%@", "현재 감지됨: %@", "Détectée actuellement : %@", "Aktuell erkannt: %@", "Detectado agora: %@", "Detectada ahora: %@"],
        "settings.addAsExpected": ["Add as Expected", "添加为预期", "加入預期", "想定に追加", "예상에 추가", "Ajouter comme attendue", "Als erwartet hinzufügen", "Adicionar como esperado", "Añadir como esperada"],
        "settings.joinedTeam": ["Team", "已加入团队", "已加入團隊", "チーム", "팀", "Équipe", "Team", "Equipe", "Equipo"],
        "settings.lastSync": ["Last sync", "最近同步", "最近同步", "最終同期", "마지막 동기화", "Dernière synchronisation", "Zuletzt synchronisiert", "Última sincronização", "Última sincronización"],
        "settings.openDashboard": ["Open Team Dashboard", "打开团队看板", "開啟團隊儀表板", "チームダッシュボードを開く", "팀 대시보드 열기", "Ouvrir le tableau de bord", "Team-Dashboard öffnen", "Abrir Painel da Equipe", "Abrir panel del equipo"],
        "settings.unpair": ["Unpair", "解除绑定", "解除綁定", "ペアリング解除", "연결 해제", "Dissocier", "Kopplung aufheben", "Desparear", "Desvincular"],
        "settings.pairCode": ["Pairing code", "配对码", "配對碼", "ペアリングコード", "연결 코드", "Code d'association", "Kopplungscode", "Código de pareamento", "Código de vinculación"],
        "settings.pairCodePrompt": ["From Add device in the dashboard, e.g. ABCD-EF23", "在看板里点“添加设备”获取，如 ABCD-EF23", "在儀表板點「新增裝置」取得，如 ABCD-EF23", "ダッシュボードの「デバイスを追加」で取得（例：ABCD-EF23）", "대시보드의 '기기 추가'에서 받기 (예: ABCD-EF23)", "Via « Ajouter un appareil » dans le tableau de bord, ex. ABCD-EF23", "Unter „Gerät hinzufügen“ im Dashboard, z. B. ABCD-EF23", "Em Adicionar dispositivo no painel, ex.: ABCD-EF23", "En Añadir dispositivo del panel, p. ej. ABCD-EF23"],
        "settings.deviceName": ["Device name", "设备名称", "裝置名稱", "デバイス名", "기기 이름", "Nom de l'appareil", "Gerätename", "Nome do dispositivo", "Nombre del dispositivo"],
        "settings.deviceNamePrompt": ["Shown in the dashboard and alerts, e.g. “US · Store A”", "看板和告警里显示的名字，如“美国站 · 店铺 A”", "儀表板和警報中顯示的名稱，如「美國站 · 店鋪 A」", "ダッシュボードと通知に表示されます（例：「US · ストア A」）", "대시보드와 알림에 표시됩니다 (예: “US · 스토어 A”)", "Affiché dans le tableau de bord et les alertes, ex. « FR · Boutique A »", "Wird im Dashboard und in Alarmen angezeigt, z. B. „DE · Shop A“", "Aparece no painel e nos alertas, ex.: “BR · Loja A”", "Se muestra en el panel y las alertas, p. ej. «ES · Tienda A»"],
        "settings.pairing": ["Pairing…", "绑定中…", "綁定中…", "ペアリング中…", "연결 중…", "Association…", "Wird gekoppelt …", "Pareando…", "Vinculando…"],
        "settings.pair": ["Pair with Team", "绑定到团队", "綁定到團隊", "チームとペアリング", "팀에 연결", "Associer à l'équipe", "Mit Team koppeln", "Parear com a Equipe", "Vincular al equipo"],
        "settings.signUp": ["Sign Up / Get a Pairing Code", "注册团队版 / 获取配对码", "註冊團隊版 / 取得配對碼", "登録・ペアリングコードを取得", "가입 / 연결 코드 받기", "S'inscrire / obtenir un code", "Registrieren / Code erhalten", "Cadastrar / Obter Código", "Registrarse / obtener código"],
        "settings.loginItemError": ["Couldn't change this setting: %@ (move NetConfirm.app to the Applications folder and try again)", "设置失败：%@（请把 NetConfirm.app 放到“应用程序”文件夹后再试）", "設定失敗：%@（請把 NetConfirm.app 移到「應用程式」檔案夾後再試）", "設定できませんでした：%@（NetConfirm.app を「アプリケーション」フォルダに移動してからもう一度お試しください）", "설정할 수 없습니다: %@ (NetConfirm.app을 응용 프로그램 폴더로 옮긴 후 다시 시도하세요)", "Impossible de modifier ce réglage : %@ (placez NetConfirm.app dans le dossier Applications et réessayez)", "Einstellung konnte nicht geändert werden: %@ (verschiebe NetConfirm.app in den Ordner „Programme“ und versuche es erneut)", "Não foi possível alterar: %@ (mova o NetConfirm.app para a pasta Aplicativos e tente de novo)", "No se pudo cambiar: %@ (mueve NetConfirm.app a la carpeta Aplicaciones y vuelve a intentarlo)"],
    ]
}
