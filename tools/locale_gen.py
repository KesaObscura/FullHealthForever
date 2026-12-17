# Generates Locale.lua (all texts, 9 languages): python3 tools/locale_gen.py Locale.lua
import sys
KEYS = []
T = {}
def add(key, en, de, ru, es, fr, pt, ko, zhcn, zhtw):
    KEYS.append(key)
    T[key] = dict(enUS=en, deDE=de, ruRU=ru, esES=es, frFR=fr, ptBR=pt, koKR=ko, zhCN=zhcn, zhTW=zhtw)

add("addonName", "Full Health Forever", "Full Health Forever", "Full Health Forever", "Full Health Forever", "Full Health Forever", "Full Health Forever", "Full Health Forever", "Full Health Forever", "Full Health Forever")
add("helpHead", "Full Health Forever %s - commands:", "Full Health Forever %s - Befehle:", "Full Health Forever %s — команды:", "Full Health Forever %s - comandos:", "Full Health Forever %s - commandes :", "Full Health Forever %s - comandos:", "Full Health Forever %s - 명령어:", "Full Health Forever %s - 命令：", "Full Health Forever %s - 指令：")
add("helpConfig",
 "/fhf - settings",
 "/fhf - Einstellungen",
 "/fhf — настройки",
 "/fhf - ajustes",
 "/fhf - réglages",
 "/fhf - configurações",
 "/fhf - 설정",
 "/fhf - 设置",
 "/fhf - 設定")
add("helpLock",
 "/fhf unlock, /fhf lock - move the frame, then lock it",
 "/fhf unlock, /fhf lock - Rahmen verschieben, dann sperren",
 "/fhf unlock, /fhf lock — передвинуть рамку, потом закрепить",
 "/fhf unlock, /fhf lock - mover el marco y luego fijarlo",
 "/fhf unlock, /fhf lock - déplacer le cadre, puis le verrouiller",
 "/fhf unlock, /fhf lock - mover o quadro e depois travá-lo",
 "/fhf unlock, /fhf lock - 프레임을 옮긴 뒤 잠그기",
 "/fhf unlock、/fhf lock - 移动框体，然后锁定",
 "/fhf unlock、/fhf lock - 移動框架，然後鎖定")
add("helpHold",
 "/fhf hold - no hints until the end of the next fight; again: hints back at once (handy in a macro)",
 "/fhf hold - keine Hinweise bis zum Ende des nächsten Kampfes; noch einmal: sofort zurück (praktisch als Makro)",
 "/fhf hold — без подсказок до конца следующего боя; ещё раз — подсказки сразу вернутся (удобно в макросе)",
 "/fhf hold - sin avisos hasta el final del próximo combate; otra vez: vuelven al momento (útil en una macro)",
 "/fhf hold - aucun signal jusqu'à la fin du prochain combat ; encore une fois : retour immédiat (pratique en macro)",
 "/fhf hold - sem avisos até o fim do próximo combate; de novo: voltam na hora (útil em uma macro)",
 "/fhf hold - 다음 전투가 끝날 때까지 알림 없음, 한 번 더 입력하면 바로 다시 켜짐 (매크로로 쓰면 편함)",
 "/fhf hold - 下一场战斗结束前不提示；再输入一次立即恢复（适合做成宏）",
 "/fhf hold - 下一場戰鬥結束前不提示；再輸入一次立即恢復（適合做成巨集）")
add("helpReset",
 "/fhf reset - frame back to its default place; /fhf reset size - default sizes; /fhf scale 50-200 - size of the whole frame",
 "/fhf reset - Rahmen an den Standardplatz; /fhf reset size - Standardgrößen; /fhf scale 50-200 - Größe des ganzen Rahmens",
 "/fhf reset — рамку на место по умолчанию; /fhf reset size — размеры по умолчанию; /fhf scale 50-200 — размер всей рамки",
 "/fhf reset - marco a su sitio por defecto; /fhf reset size - tamaños por defecto; /fhf scale 50-200 - tamaño de todo el marco",
 "/fhf reset - cadre à sa place par défaut ; /fhf reset size - tailles par défaut ; /fhf scale 50-200 - taille de tout le cadre",
 "/fhf reset - quadro ao lugar padrão; /fhf reset size - tamanhos padrão; /fhf scale 50-200 - tamanho do quadro inteiro",
 "/fhf reset - 프레임을 기본 위치로, /fhf reset size - 기본 크기로, /fhf scale 50-200 - 프레임 전체 크기",
 "/fhf reset - 框体回到默认位置；/fhf reset size - 默认大小；/fhf scale 50-200 - 整个框体的大小",
 "/fhf reset - 框架回到預設位置；/fhf reset size - 預設大小；/fhf scale 50-200 - 整個框架的大小")
add("helpProfile",
 "/fhf profile own | shared - own profile for this character or the shared one",
 "/fhf profile own | shared - eigenes Profil für diesen Charakter oder das gemeinsame",
 "/fhf profile own | shared — своё профиль для этого персонажа или общий".replace("своё профиль", "свой профиль"),
 "/fhf profile own | shared - perfil propio para este personaje o el compartido",
 "/fhf profile own | shared - profil propre à ce personnage ou profil partagé",
 "/fhf profile own | shared - perfil próprio para este personagem ou o compartilhado",
 "/fhf profile own | shared - 이 캐릭터 전용 프로필 또는 공용 프로필",
 "/fhf profile own | shared - 此角色专用配置或共享配置",
 "/fhf profile own | shared - 此角色專用設定檔或共用設定檔")
add("helpStatus",
 "/fhf status - what the addon found (for bug reports)",
 "/fhf status - was das Addon gefunden hat (für Fehlerberichte)",
 "/fhf status — что нашёл аддон (для сообщений об ошибках)",
 "/fhf status - lo que encontró el addon (para informar errores)",
 "/fhf status - ce que l'addon a trouvé (pour signaler un bug)",
 "/fhf status - o que o addon encontrou (para relatar erros)",
 "/fhf status - 애드온이 찾은 것 (버그 신고용)",
 "/fhf status - 插件找到的内容（用于报告错误）",
 "/fhf status - 插件找到的內容（用於回報錯誤）")
add("bugReport",
 "Found a bug or missing something? Tell us: %s",
 "Fehler gefunden oder fehlt dir etwas? Sag es uns: %s",
 "Нашёл ошибку или чего-то не хватает? Напиши нам: %s",
 "¿Encontraste un error o te falta algo? Cuéntanos: %s",
 "Un bug ou il te manque quelque chose ? Dis-le-nous : %s",
 "Achou um erro ou sente falta de algo? Conte para nós: %s",
 "버그를 찾았거나 필요한 기능이 있나요? 알려 주세요: %s",
 "发现错误或缺少功能？告诉我们：%s",
 "發現錯誤或缺少功能？告訴我們：%s")
add("unknown",
 "Unknown command. Type /fhf for help.",
 "Unbekannter Befehl. Gib /fhf für die Hilfe ein.",
 "Неизвестная команда. Набери /fhf для справки.",
 "Comando desconocido. Escribe /fhf para ver la ayuda.",
 "Commande inconnue. Tape /fhf pour l'aide.",
 "Comando desconhecido. Digite /fhf para ajuda.",
 "알 수 없는 명령어입니다. 도움말은 /fhf 를 입력하세요.",
 "未知命令。输入 /fhf 查看帮助。",
 "未知指令。輸入 /fhf 查看說明。")
add("locked", "Frame locked.", "Rahmen gesperrt.", "Рамка закреплена.", "Marco fijado.", "Cadre verrouillé.", "Quadro travado.", "프레임이 잠겼습니다.", "框体已锁定。", "框架已鎖定。")
add("unlocked",
 "Frame unlocked: drag it where you want it, then /fhf lock.",
 "Rahmen entsperrt: zieh ihn an die gewünschte Stelle, dann /fhf lock.",
 "Рамка откреплена: перетащи её куда нужно, потом /fhf lock.",
 "Marco desbloqueado: arrástralo adonde quieras y luego /fhf lock.",
 "Cadre déverrouillé : fais-le glisser où tu veux, puis /fhf lock.",
 "Quadro destravado: arraste para onde quiser e depois /fhf lock.",
 "프레임 잠금 해제: 원하는 곳으로 끌어다 놓은 뒤 /fhf lock.",
 "框体已解锁：拖到想要的位置，然后 /fhf lock。",
 "框架已解鎖：拖到想要的位置，然後 /fhf lock。")
add("autoLocked", "Fight started: frame locked.", "Kampf beginnt: Rahmen gesperrt.", "Бой начался: рамка закреплена.", "Empieza el combate: marco fijado.", "Le combat commence : cadre verrouillé.", "O combate começou: quadro travado.", "전투 시작: 프레임이 잠겼습니다.", "战斗开始：框体已锁定。", "戰鬥開始：框架已鎖定。")
add("holdOn",
 "Hints on hold until the end of the next fight.",
 "Hinweise pausiert bis zum Ende des nächsten Kampfes.",
 "Подсказки на паузе до конца следующего боя.",
 "Avisos en pausa hasta el final del próximo combate.",
 "Signaux en pause jusqu'à la fin du prochain combat.",
 "Avisos em pausa até o fim do próximo combate.",
 "다음 전투가 끝날 때까지 알림을 멈춥니다.",
 "提示暂停，直到下一场战斗结束。",
 "提示暫停，直到下一場戰鬥結束。")
add("holdOff", "Hints are back.", "Hinweise sind wieder da.", "Подсказки снова работают.", "Los avisos vuelven.", "Les signaux sont de retour.", "Os avisos voltaram.", "알림이 다시 켜졌습니다.", "提示已恢复。", "提示已恢復。")
add("posReset", "Frame back to its default place.", "Rahmen zurück am Standardplatz.", "Рамка на месте по умолчанию.", "Marco en su sitio por defecto.", "Cadre remis à sa place par défaut.", "Quadro de volta ao lugar padrão.", "프레임이 기본 위치로 돌아갔습니다.", "框体已回到默认位置。", "框架已回到預設位置。")
add("profShared", "This character uses the shared profile.", "Dieser Charakter nutzt das gemeinsame Profil.", "Этот персонаж использует общий профиль.", "Este personaje usa el perfil compartido.", "Ce personnage utilise le profil partagé.", "Este personagem usa o perfil compartilhado.", "이 캐릭터는 공용 프로필을 사용합니다.", "此角色使用共享配置。", "此角色使用共用設定檔。")
add("profOwn", "This character uses its own profile.", "Dieser Charakter nutzt ein eigenes Profil.", "Этот персонаж использует свой профиль.", "Este personaje usa su propio perfil.", "Ce personnage utilise son propre profil.", "Este personagem usa o próprio perfil.", "이 캐릭터는 전용 프로필을 사용합니다.", "此角色使用专用配置。", "此角色使用專用設定檔。")
add("profNone",
 "The game has not told the character's name yet: try again in a moment.",
 "Das Spiel kennt den Namen des Charakters noch nicht: versuch es gleich noch einmal.",
 "Игра ещё не сообщила имя персонажа: попробуй через пару секунд.",
 "El juego aún no ha dado el nombre del personaje: inténtalo de nuevo en un momento.",
 "Le jeu n'a pas encore donné le nom du personnage : réessaie dans un instant.",
 "O jogo ainda não informou o nome do personagem: tente de novo em instantes.",
 "게임이 아직 캐릭터 이름을 알려 주지 않았습니다. 잠시 후 다시 시도하세요.",
 "游戏尚未提供角色名称：请稍后再试。",
 "遊戲尚未提供角色名稱：請稍後再試。")
add("profReset", "Profile back to the defaults.", "Profil auf die Standardwerte zurückgesetzt.", "Профиль сброшен к значениям по умолчанию.", "Perfil restablecido a los valores por defecto.", "Profil remis aux valeurs par défaut.", "Perfil voltou ao padrão.", "프로필이 기본값으로 돌아갔습니다.", "配置已恢复默认。", "設定檔已恢復預設。")
add("holdLabel", "HOLD", "PAUSE", "ПАУЗА", "PAUSA", "PAUSE", "PAUSA", "보류", "暂停", "暫停")
add("aggroLabel", "AGGRO", "AGGRO", "АГРО", "AGGRO", "AGGRO", "AGGRO", "어그로", "仇恨", "仇恨")
add("lostLabel",
 "LOST",
 "WEG",
 "УШЁЛ",
 "PERDIDO",
 "PERDU",
 "PERDIDO",
 "놓침",
 "丢失",
 "丟失")
add("dragTip",
 "Drag to move the frame. Lock it with the button above or in the settings.",
 "Ziehen verschiebt den Rahmen. Sperren mit der Schaltfläche darüber oder in den Einstellungen.",
 "Перетащи, чтобы передвинуть рамку. Закрепить — кнопкой сверху или в настройках.",
 "Arrastra para mover el marco. Fíjalo con el botón de arriba o en los ajustes.",
 "Fais glisser pour déplacer le cadre. Verrouille-le avec le bouton au-dessus ou dans les réglages.",
 "Arraste para mover o quadro. Trave com o botão acima ou nas configurações.",
 "끌어서 프레임을 옮깁니다. 위의 버튼이나 설정에서 잠급니다.",
 "拖动以移动框体。用上方按钮或在设置中锁定。",
 "拖動以移動框架。用上方按鈕或在設定中鎖定。")
add("tipDragWindow",
 "Drag the title to move the window. Esc closes it.",
 "Am Titel ziehen verschiebt das Fenster. Esc schließt es.",
 "Перетащи за заголовок, чтобы передвинуть окно. Esc закрывает его.",
 "Arrastra el título para mover la ventana. Esc la cierra.",
 "Fais glisser le titre pour déplacer la fenêtre. Échap la ferme.",
 "Arraste o título para mover a janela. Esc fecha.",
 "제목을 끌어서 창을 옮깁니다. Esc 키로 닫습니다.",
 "拖动标题以移动窗口。Esc 关闭。",
 "拖動標題以移動視窗。Esc 關閉。")
add("cmpLeft", "Left-click", "Linksklick", "Левый клик", "Clic izquierdo", "Clic gauche", "Clique esquerdo", "왼쪽 클릭", "左键", "左鍵")
add("cmpRight", "Right-click", "Rechtsklick", "Правый клик", "Clic derecho", "Clic droit", "Clique direito", "오른쪽 클릭", "右键", "右鍵")
add("cmpSettings", "Settings", "Einstellungen", "Настройки", "Opciones", "Options", "Opções", "설정", "设置", "設定")
add("roleAutoNone",
 "Automatic (no role: %s)",
 "Automatisch (keine Rolle: %s)",
 "Авто (нет роли: %s)",
 "Automático (sin rol: %s)",
 "Automatique (sans rôle : %s)",
 "Automático (sem função: %s)",
 "자동 (역할 없음: %s)",
 "自动（无职责：%s）",
 "自動（無職責：%s）")
add("roleNoneHint",
 "You have no role in this group: the damage dealer lines are used. Pick your role in the group, or in /fhf.",
 "Du hast keine Rolle in dieser Gruppe: es gelten die Linien für Schadensverursacher. Wähle deine Rolle in der Gruppe oder in /fhf.",
 "У тебя нет роли в этой группе: работают линии бойца. Выбери роль в группе или в /fhf.",
 "No tienes rol en este grupo: se usan las líneas de daño. Elige tu rol en el grupo o en /fhf.",
 "Tu n'as pas de rôle dans ce groupe : les lignes des dégâts sont utilisées. Choisis ton rôle dans le groupe ou dans /fhf.",
 "Você não tem função neste grupo: valem as linhas de dano. Escolha sua função no grupo ou em /fhf.",
 "이 파티에서 역할이 없습니다: 공격 담당 기준선을 씁니다. 파티에서 역할을 고르거나 /fhf 에서 고르세요.",
 "你在这个队伍中没有职责：使用伤害输出的线。请在队伍中或 /fhf 里选择职责。",
 "你在這個隊伍中沒有職責：使用傷害輸出的線。請在隊伍中或 /fhf 裡選擇職責。")
add("cmpLock",
 "Lock the frame",
 "Rahmen sperren",
 "Закрепить рамку",
 "Fijar el marco",
 "Verrouiller le cadre",
 "Travar o quadro",
 "프레임 잠금",
 "锁定框体",
 "鎖定框架")
add("cmpMove", "Move the frame", "Rahmen verschieben", "Передвинуть рамку", "Mover el marco", "Déplacer le cadre", "Mover o quadro", "프레임 이동", "移动框体", "移動框架")
add("optUnlock", "Unlock frame (test mode)", "Rahmen entsperren (Testmodus)", "Разблокировать рамку (режим теста)", "Desbloquear marco (modo prueba)", "Déverrouiller le cadre (mode test)", "Destravar quadro (modo teste)", "프레임 잠금 해제 (테스트 모드)", "解锁框体（测试模式）", "解鎖框架（測試模式）")
add("tipUnlock",
 "Drag the frame. Everything that is switched on shows and lights up, whatever your health or bags, so you see how it looks. Switch it off when done; a fight locks it too.",
 "Zieh den Rahmen. Alles Eingeschaltete wird angezeigt und leuchtet, egal wie viel Gesundheit du hast oder was in den Taschen ist, damit du siehst, wie es aussieht. Danach wieder ausschalten; ein Kampf sperrt ihn auch.",
 "Перетащи рамку. Всё, что включено, показывается и горит независимо от здоровья и сумок — видно, как это выглядит. Когда закончишь, выключи; бой тоже её закрепит.",
 "Arrastra el marco. Todo lo activado se muestra e ilumina, sea cual sea tu salud o tus bolsas, para que veas cómo queda. Desactívalo al terminar; un combate también lo fija.",
 "Fais glisser le cadre. Tout ce qui est activé s'affiche et s'allume, quels que soient ta santé et tes sacs, pour que tu voies le rendu. Désactive-le ensuite ; un combat le verrouille aussi.",
 "Arraste o quadro. Tudo o que está ativado aparece e acende, não importa sua vida ou suas bolsas, para você ver como fica. Desative ao terminar; um combate também o trava.",
 "프레임을 끌어 옮기세요. 켜 둔 것은 생명력이나 가방과 상관없이 모두 표시되고 켜져서 모습을 볼 수 있습니다. 끝나면 끄세요. 전투가 시작되어도 잠깁니다.",
 "拖动框体。所有已开启的内容都会显示并亮起，不管生命和背包如何，方便你看效果。完成后请关闭；战斗也会锁定它。",
 "拖動框架。所有已開啟的內容都會顯示並亮起，不管生命和背包如何，方便你看效果。完成後請關閉；戰鬥也會鎖定它。")
add("btnLock", "Lock", "Sperren", "Закрепить", "Bloquear", "Verrouiller", "Travar", "잠금", "锁定", "鎖定")
add("tipBtnLock",
 "Locks the frame: icons light up only when they should, and it can no longer be dragged.",
 "Sperrt den Rahmen: Symbole leuchten nur noch, wenn sie sollen, und er lässt sich nicht mehr ziehen.",
 "Закрепляет рамку: иконки загораются только тогда, когда нужно, и её больше нельзя тащить.",
 "Bloquea el marco: los iconos solo se iluminan cuando deben y ya no se puede arrastrar.",
 "Verrouille le cadre : les icônes ne s'allument plus que quand il le faut, et il ne peut plus être déplacé.",
 "Trava o quadro: os ícones só acendem quando devem e ele não pode mais ser arrastado.",
 "프레임을 잠급니다: 아이콘은 필요할 때만 켜지고 더 이상 끌 수 없습니다.",
 "锁定框体：图标只在需要时亮起，且不能再拖动。",
 "鎖定框架：圖示只在需要時亮起，且不能再拖動。")
add("btnSettings", "Settings", "Einstellungen", "Настройки", "Ajustes", "Réglages", "Configurações", "설정", "设置", "設定")
add("tipBtnSettings", "Opens the settings window.", "Öffnet das Einstellungsfenster.", "Открывает окно настроек.", "Abre la ventana de ajustes.", "Ouvre la fenêtre des réglages.", "Abre a janela de configurações.", "설정 창을 엽니다.", "打开设置窗口。", "開啟設定視窗。")
add("secDanger", "When to light up", "Wann aufleuchten", "Когда загораться", "Cuándo iluminarse", "Quand s'allumer", "Quando acender", "켜지는 때", "何时亮起", "何時亮起")
add("secIcons", "Icons", "Symbole", "Иконки", "Iconos", "Icônes", "Ícones", "아이콘", "图标", "圖示")
add("secBar", "Health bar", "Gesundheitsleiste", "Полоса здоровья", "Barra de salud", "Barre de santé", "Barra de vida", "생명력 바", "生命条", "生命條")
add("optOnlyCombat", "Show only in combat", "Nur im Kampf zeigen", "Показывать только в бою", "Mostrar solo en combate", "Afficher seulement en combat", "Mostrar só em combate", "전투 중에만 표시", "仅在战斗中显示", "僅在戰鬥中顯示")
add("tipOnlyCombat",
 "Out of combat the bar and the icons are hidden. While the settings are open or the frame is unlocked, it always shows. Off: the bar shows out of combat too; potions, healthstones and defensives still light up only in a fight.",
 "Außerhalb des Kampfes sind Leiste und Symbole versteckt. Bei offenen Einstellungen oder entsperrtem Rahmen ist er immer sichtbar. Aus: die Leiste zeigt sich auch außerhalb des Kampfes; Tränke, Gesundheitssteine und Verteidigung leuchten trotzdem nur im Kampf.",
 "Вне боя полоса и иконки скрыты. Пока открыты настройки или рамка откреплена, она видна всегда. Выключено: полоса видна и вне боя; зелья, камни здоровья и защитные всё равно загораются только в бою.",
 "Fuera de combate la barra y los iconos se ocultan. Con los ajustes abiertos o el marco desbloqueado se ve siempre. Desactivado: la barra también se ve fuera de combate; pociones, piedras de salud y defensas solo se iluminan en combate.",
 "Hors combat, la barre et les icônes sont cachées. Réglages ouverts ou cadre déverrouillé : toujours visible. Désactivé : la barre s'affiche aussi hors combat ; potions, pierres de soins et défenses ne s'allument qu'en combat.",
 "Fora de combate a barra e os ícones ficam ocultos. Com as configurações abertas ou o quadro destravado, aparece sempre. Desligado: a barra aparece também fora de combate; poções, pedras de vida e defesas só acendem em combate.",
 "전투 밖에서는 바와 아이콘이 숨겨집니다. 설정이 열려 있거나 프레임 잠금이 풀려 있으면 항상 보입니다. 끄면 전투 밖에서도 바가 보이며, 물약·생명석·방어 기술은 여전히 전투 중에만 켜집니다.",
 "战斗外隐藏生命条和图标。设置打开或框体解锁时始终显示。关闭：战斗外也显示生命条；药水、治疗石和防御技能仍只在战斗中亮起。",
 "戰鬥外隱藏生命條和圖示。設定開啟或框架解鎖時始終顯示。關閉：戰鬥外也顯示生命條；藥水、治療石和防禦技能仍只在戰鬥中亮起。")
add("showSolo", "Solo", "Solo", "Соло", "Solo", "Solo", "Solo", "솔로", "单人", "單人")
add("showParty", "In a party", "In der Gruppe", "В группе", "En grupo", "En groupe", "Em grupo", "파티", "小队中", "隊伍中")
add("showRaid", "In a raid", "Im Schlachtzug", "В рейде", "En banda", "En raid", "Em raide", "공격대", "团队中", "團隊中")
add("tipShowIn",
 "Where the frame shows. Switched off: hidden there.",
 "Wo der Rahmen erscheint. Ausgeschaltet: dort versteckt.",
 "Где показывать рамку. Выключено — там она скрыта.",
 "Dónde se muestra el marco. Desactivado: oculto allí.",
 "Où le cadre s'affiche. Désactivé : caché à cet endroit.",
 "Onde o quadro aparece. Desligado: oculto ali.",
 "프레임을 표시할 곳입니다. 끄면 그곳에서는 숨겨집니다.",
 "在何处显示框体。关闭：在该处隐藏。",
 "在何處顯示框架。關閉：在該處隱藏。")
add("optLanguage", "Language", "Sprache", "Язык", "Idioma", "Langue", "Idioma", "언어", "语言", "語言")
add("tipLanguage",
 "Language of the addon's texts. Changes at once.",
 "Sprache der Texte des Addons. Wechselt sofort.",
 "Язык текстов аддона. Меняется сразу.",
 "Idioma de los textos del addon. Cambia al momento.",
 "Langue des textes de l'addon. Change tout de suite.",
 "Idioma dos textos do addon. Muda na hora.",
 "애드온 텍스트의 언어. 바로 바뀝니다.",
 "插件文字的语言。立即生效。",
 "插件文字的語言。立即生效。")
add("langAuto", "Game language", "Spielsprache", "Язык игры", "Idioma del juego", "Langue du jeu", "Idioma do jogo", "게임 언어", "游戏语言", "遊戲語言")
add("optRole", "Role", "Rolle", "Роль", "Rol", "Rôle", "Função", "역할", "职责", "職責")
add("tipRole",
 "Automatic: the role the group gives you; solo counts as damage. Tank: own defensives first, one line, the aggro icon shows a target that is not on you. Healer: healthstone first, potion last (it shares the cooldown with your mana potion).",
 "Automatisch: die Rolle, die dir die Gruppe gibt; solo zählt als Schaden. Tank: eigene Verteidigung zuerst, eine Linie, das Aggro-Symbol zeigt ein Ziel, das nicht dich angreift. Heiler: Gesundheitsstein zuerst, Trank zuletzt (er teilt die Abklingzeit mit deinem Manatrank).",
 "Автоматически — роль, которую тебе даёт группа; соло считается уроном. Танк: сначала свои защитные, одна линия, значок агро показывает цель, которая бьёт не тебя. Хилер: сначала камень здоровья, зелье последним (у него общий кулдаун с зельем маны).",
 "Automático: el rol que te da el grupo; en solitario cuenta como daño. Tanque: primero tus defensas, una sola línea, el icono de amenaza muestra un objetivo que no te ataca a ti. Sanador: primero la piedra de salud, la poción al final (comparte el tiempo de reutilización con tu poción de maná).",
 "Automatique : le rôle que te donne le groupe ; en solo, compte comme dégâts. Tank : tes défenses d'abord, une seule ligne, l'icône de menace montre une cible qui ne te frappe pas. Soigneur : pierre de soins d'abord, potion en dernier (elle partage le temps de recharge avec ta potion de mana).",
 "Automático: a função que o grupo te dá; solo conta como dano. Tanque: suas defesas primeiro, uma só linha, o ícone de aggro mostra um alvo que não está em você. Curador: pedra de vida primeiro, poção por último (ela divide a recarga com a poção de mana).",
 "자동: 파티가 정해 준 역할, 솔로는 공격 담당으로 칩니다. 방어 담당: 자신의 방어 기술 먼저, 기준선 하나, 어그로 아이콘은 나를 치지 않는 대상을 보여 줍니다. 치유 담당: 생명석 먼저, 물약은 마지막 (마나 물약과 재사용 대기시간을 공유함).",
 "自动：队伍给你的职责；单人算作伤害。坦克：先用自己的防御技能，只有一条线，仇恨图标表示目标没在打你。治疗：先用治疗石，药水最后（与法力药水共享冷却）。",
 "自動：隊伍給你的職責；單人算作傷害。坦克：先用自己的防禦技能，只有一條線，仇恨圖示表示目標沒在打你。治療：先用治療石，藥水最後（與法力藥水共用冷卻）。")
add("roleAuto", "Automatic", "Automatisch", "Автоматически", "Automático", "Automatique", "Automático", "자동", "自动", "自動")
add("roleTank", "Tank", "Tank", "Танк", "Tanque", "Tank", "Tanque", "방어 담당", "坦克", "坦克")
add("roleHealer", "Healer", "Heiler", "Хилер", "Sanador", "Soigneur", "Curador", "치유 담당", "治疗", "治療")
add("roleDps", "Damage / solo", "Schaden / solo", "Урон / соло", "Daño / solo", "Dégâts / solo", "Dano / solo", "공격 담당 / 솔로", "伤害 / 单人", "傷害 / 單人")
add("optThrAggro", "Line, mob on you", "Linie, Gegner auf dir", "Линия, моб на тебе", "Línea, enemigo encima", "Ligne, ennemi sur toi", "Linha, inimigo em você", "기준선, 적이 나를 공격", "线：怪在打你", "線：怪在打你")
add("tipThrAggro",
 "Icons light up when your health is below this line AND the heals being cast on you will not lift it above. Used while a mob is on you (also solo in a fight).",
 "Symbole leuchten, wenn deine Gesundheit unter dieser Linie ist UND die Heilungen, die gerade auf dich gewirkt werden, sie nicht darüber heben. Gilt, solange ein Gegner dich angreift (auch solo im Kampf).",
 "Иконки загораются, когда здоровье ниже этой линии И хил, который сейчас кастуют на тебя, не поднимет его выше. Действует, пока моб бьёт тебя (и соло в бою).",
 "Los iconos se iluminan cuando tu salud está por debajo de esta línea Y las curaciones que te están lanzando no la subirán por encima. Se usa mientras un enemigo te ataca (también en solitario en combate).",
 "Les icônes s'allument quand ta santé est sous cette ligne ET que les soins en cours d'incantation sur toi ne la feront pas remonter au-dessus. Utilisée tant qu'un ennemi te frappe (aussi en solo en combat).",
 "Os ícones acendem quando sua vida está abaixo desta linha E as curas sendo lançadas em você não vão subi-la acima. Vale enquanto um inimigo está em você (também solo em combate).",
 "생명력이 이 기준선 아래이고, 지금 나에게 시전 중인 치유로도 그 위로 올라가지 않을 때 아이콘이 켜집니다. 적이 나를 공격하는 동안 적용 (솔로 전투 포함).",
 "当你的生命低于这条线，并且正在对你施放的治疗不会把它抬到线以上时，图标亮起。在怪打你时使用（单人战斗也是）。",
 "當你的生命低於這條線，並且正在對你施放的治療不會把它抬到線以上時，圖示亮起。在怪打你時使用（單人戰鬥也是）。")
add("optThrNoAggro", "Line, no mob on you", "Linie, kein Gegner auf dir", "Линия, моб не на тебе", "Línea, sin enemigo encima", "Ligne, aucun ennemi sur toi", "Linha, sem inimigo em você", "기준선, 나를 공격하는 적 없음", "线：没有怪打你", "線：沒有怪打你")
add("tipThrNoAggro",
 "The same line while no mob is on you: lower, because nobody hits you right now.",
 "Dieselbe Linie, solange dich kein Gegner angreift: niedriger, weil dich gerade niemand trifft.",
 "Та же линия, пока моб не на тебе: ниже, потому что тебя сейчас никто не бьёт.",
 "La misma línea mientras ningún enemigo te ataca: más baja, porque ahora nadie te golpea.",
 "La même ligne tant qu'aucun ennemi ne te frappe : plus basse, car personne ne te tape en ce moment.",
 "A mesma linha enquanto nenhum inimigo está em você: mais baixa, porque ninguém está te batendo agora.",
 "나를 공격하는 적이 없을 때의 기준선: 지금은 아무도 나를 때리지 않으니 더 낮습니다.",
 "没有怪打你时的线：更低，因为此刻没人在打你。",
 "沒有怪打你時的線：更低，因為此刻沒人在打你。")
add("optThrTank", "Line, tank", "Linie, Tank", "Линия, танк", "Línea, tanque", "Ligne, tank", "Linha, tanque", "기준선, 방어 담당", "线：坦克", "線：坦克")
add("tipThrTank",
 "The line for tanks: lower, and the same with or without aggro (a tank is hit all the time).",
 "Die Linie für Tanks: tiefer und mit oder ohne Aggro gleich (ein Tank wird ständig getroffen).",
 "Линия для танков: ниже, и одна и та же с агро и без (танка бьют всё время).",
 "La línea para tanques: más baja e igual con o sin amenaza (a un tanque le pegan todo el rato).",
 "La ligne des tanks : plus basse, et la même avec ou sans menace (un tank est frappé tout le temps).",
 "A linha para tanques: mais baixa e igual com ou sem aggro (o tanque apanha o tempo todo).",
 "방어 담당용 기준선: 더 낮고, 어그로와 상관없이 같습니다 (방어 담당은 계속 맞으니까요).",
 "坦克用的线：更低，有没有仇恨都一样（坦克一直在挨打）。",
 "坦克用的線：更低，有沒有仇恨都一樣（坦克一直在挨打）。")
add("optCalm", "Show ready icons dimmed", "Bereite Symbole gedimmt zeigen", "Показывать готовые иконки приглушённо", "Mostrar iconos listos atenuados", "Afficher les icônes prêtes atténuées", "Mostrar ícones prontos esmaecidos", "준비된 아이콘을 흐리게 표시", "淡显已就绪的图标", "淡顯已就緒的圖示")
add("tipCalm",
 "On: ready icons also show dimmed without danger, and grey while they are not ready, so you see what you have. Off (as Full Mana Forever): an icon shows only when it lights up.",
 "An: bereite Symbole erscheinen auch ohne Gefahr gedimmt und grau, solange sie nicht bereit sind, damit du siehst, was du hast. Aus (wie Full Mana Forever): ein Symbol erscheint nur, wenn es aufleuchtet.",
 "Включено: готовые иконки видны приглушённо и без опасности, а не готовые — серыми, так видно, что у тебя есть. Выключено (как в Full Mana Forever): иконка появляется, только когда загорается.",
 "Activado: los iconos listos se ven atenuados también sin peligro, y en gris mientras no están listos, para que sepas lo que tienes. Desactivado (como Full Mana Forever): un icono aparece solo cuando se ilumina.",
 "Activé : les icônes prêtes s'affichent atténuées même sans danger, et grises tant qu'elles ne sont pas prêtes, pour que tu voies ce que tu as. Désactivé (comme Full Mana Forever) : une icône n'apparaît que quand elle s'allume.",
 "Ligado: ícones prontos aparecem esmaecidos também sem perigo, e cinza enquanto não estão prontos, para você ver o que tem. Desligado (como o Full Mana Forever): um ícone só aparece quando acende.",
 "켜기: 위험이 없어도 준비된 아이콘을 흐리게, 준비되지 않은 아이콘은 회색으로 보여 주어 가진 것을 알 수 있습니다. 끄기 (Full Mana Forever처럼): 아이콘은 켜질 때만 나타납니다.",
 "开启：没有危险时也淡淡显示已就绪的图标，未就绪的显示为灰色，方便看到你有什么。关闭（和 Full Mana Forever 一样）：图标只在亮起时出现。",
 "開啟：沒有危險時也淡淡顯示已就緒的圖示，未就緒的顯示為灰色，方便看到你有什麼。關閉（和 Full Mana Forever 一樣）：圖示只在亮起時出現。")
add("grp_stone", "Healthstone", "Gesundheitsstein", "Камень здоровья", "Piedra de salud", "Pierre de soins", "Pedra de vida", "생명석", "治疗石", "治療石")
add("grp_potion", "Healing potion", "Heiltrank", "Лечебное зелье", "Poción de sanación", "Potion de soins", "Poção de cura", "치유 물약", "治疗药水", "治療藥水")
add("grp_bandage", "Bandage", "Verband", "Бинт", "Venda", "Bandage", "Atadura", "붕대", "绷带", "繃帶")
add("grp_defensive", "Own defensive spells", "Eigene Verteidigungszauber", "Свои защитные умения", "Hechizos defensivos propios", "Tes sorts défensifs", "Feitiços defensivos próprios", "자신의 방어 주문", "自身防御技能", "自身防禦技能")
add("tipGrp_stone", "The strongest healthstone in your bags.", "Der stärkste Gesundheitsstein in deinen Taschen.", "Самый сильный камень здоровья в сумках.", "La piedra de salud más fuerte de tus bolsas.", "La pierre de soins la plus forte de tes sacs.", "A pedra de vida mais forte das suas bolsas.", "가방에 있는 가장 강한 생명석.", "背包里最强的治疗石。", "背包裡最強的治療石。")
add("tipGrp_potion", "The strongest healing potion in your bags.", "Der stärkste Heiltrank in deinen Taschen.", "Самое сильное лечебное зелье в сумках.", "La poción de sanación más fuerte de tus bolsas.", "La potion de soins la plus forte de tes sacs.", "A poção de cura mais forte das suas bolsas.", "가방에 있는 가장 강한 치유 물약.", "背包里最强的治疗药水。", "背包裡最強的治療藥水。")
add("tipGrp_bandage",
 "The strongest bandage you can use. Lights up only while no mob is on you (damage stops a bandage) and not within 60 s of the last one.",
 "Der stärkste Verband, den du benutzen kannst. Leuchtet nur, solange dich kein Gegner angreift (Schaden bricht den Verband ab), und nicht innerhalb von 60 s nach dem letzten.",
 "Самый сильный бинт, который ты можешь наложить. Загорается, только пока моб не на тебе (урон сбивает бинт), и не раньше чем через 60 с после прошлого.",
 "La venda más fuerte que puedes usar. Se ilumina solo mientras ningún enemigo te ataca (el daño interrumpe la venda) y no antes de 60 s desde la última.",
 "Le bandage le plus fort que tu peux utiliser. S'allume seulement tant qu'aucun ennemi ne te frappe (les dégâts l'interrompent) et pas moins de 60 s après le dernier.",
 "A atadura mais forte que você pode usar. Acende só enquanto nenhum inimigo está em você (dano interrompe a atadura) e não antes de 60 s da última.",
 "사용할 수 있는 가장 강한 붕대. 나를 공격하는 적이 없을 때만 켜지고 (피해를 받으면 붕대가 끊김), 마지막 붕대 후 60초 안에는 켜지지 않습니다.",
 "你能使用的最强绷带。只在没有怪打你时亮起（受到伤害会打断绷带），且上次使用后 60 秒内不亮。",
 "你能使用的最強繃帶。只在沒有怪打你時亮起（受到傷害會打斷繃帶），且上次使用後 60 秒內不亮。")
add("tipGrp_defensive",
 "Your class's defensive spells (e.g. Shield Wall, Evasion, Ice Block, Lay on Hands). Paladin tanks: no Divine Shield or Divine Protection (they drop the aggro).",
 "Die Verteidigungszauber deiner Klasse (z. B. Schildwall, Entrinnen, Eisblock, Handauflegung). Paladin-Tanks: kein Gottesschild und kein Göttlicher Schutz (sie lassen die Aggro fallen).",
 "Защитные умения твоего класса (например, Глухая оборона, Ускользание, Ледяная глыба, Возложение рук). Паладину-танку — без Божественного щита и Божественной защиты (они сбрасывают агро).",
 "Los hechizos defensivos de tu clase (p. ej. Muro de escudo, Evasión, Bloque de hielo, Imposición de manos). Paladines tanque: sin Escudo divino ni Protección divina (pierden la amenaza).",
 "Les sorts défensifs de ta classe (par ex. Mur protecteur, Évasion, Bloc de glace, Imposition des mains). Paladins tanks : pas de Bouclier divin ni de Protection divine (ils font perdre la menace).",
 "Os feitiços defensivos da sua classe (ex.: Parede de Escudos, Evasão, Bloco de Gelo, Impor as Mãos). Paladinos tanque: sem Escudo Divino nem Proteção Divina (eles perdem o aggro).",
 "직업의 방어 주문 (예: 방패의 벽, 회피, 얼음 덩이, 신의 축복). 성기사 방어 담당: 천상의 보호막과 신의 가호는 제외 (어그로를 잃음).",
 "你职业的防御技能（如盾墙、闪避、寒冰屏障、圣疗术）。圣骑士坦克：不含圣盾术和圣佑术（会丢失仇恨）。",
 "你職業的防禦技能（如盾牆、閃避、寒冰屏障、聖療術）。聖騎士坦克：不含聖盾術和聖佑術（會失去仇恨）。")
add("optIconSize", "Icon size", "Symbolgröße", "Размер иконок", "Tamaño de los iconos", "Taille des icônes", "Tamanho dos ícones", "아이콘 크기", "图标大小", "圖示大小")
add("tipIconSize", "Width and height of the icons.", "Breite und Höhe der Symbole.", "Ширина и высота иконок.", "Ancho y alto de los iconos.", "Largeur et hauteur des icônes.", "Largura e altura dos ícones.", "아이콘의 너비와 높이.", "图标的宽度和高度。", "圖示的寬度和高度。")
add("optHealthText", "Health text", "Gesundheitstext", "Текст здоровья", "Texto de salud", "Texte de santé", "Texto de vida", "생명력 텍스트", "生命文字", "生命文字")
add("tipHealthText",
 "What the bar shows as text.",
 "Was die Leiste als Text zeigt.",
 "Что полоса показывает текстом.",
 "Lo que la barra muestra como texto.",
 "Ce que la barre affiche en texte.",
 "O que a barra mostra como texto.",
 "바에 텍스트로 표시할 내용.",
 "生命条上显示的文字。",
 "生命條上顯示的文字。")
add("htPercent", "Percent", "Prozent", "Проценты", "Porcentaje", "Pourcentage", "Porcentagem", "백분율", "百分比", "百分比")
add("htValue", "Value", "Wert", "Значение", "Valor", "Valeur", "Valor", "수치", "数值", "數值")
add("htBoth", "Both", "Beides", "Оба", "Ambos", "Les deux", "Ambos", "둘 다", "两者", "兩者")
add("htOff", "Off", "Aus", "Нет", "Ninguno", "Aucun", "Nenhum", "끄기", "关闭", "關閉")
add("optShadow", "Shadow", "Schatten", "Тень", "Sombra", "Ombre", "Sombra", "그림자", "阴影", "陰影")
add("tipShadow",
 "A dark red bar under your health shows where it was this many seconds ago: the bigger the gap, the faster you are losing health.",
 "Eine dunkelrote Leiste unter deiner Gesundheit zeigt, wo sie vor so vielen Sekunden war: je größer die Lücke, desto schneller verlierst du Gesundheit.",
 "Тёмно-красная полоса под здоровьем показывает, где оно было столько секунд назад: чем больше разрыв, тем быстрее ты теряешь здоровье.",
 "Una barra rojo oscuro bajo tu salud muestra dónde estaba hace tantos segundos: cuanto mayor el hueco, más rápido pierdes salud.",
 "Une barre rouge foncé sous ta santé montre où elle était il y a autant de secondes : plus l'écart est grand, plus tu perds de la santé vite.",
 "Uma barra vermelho-escura sob sua vida mostra onde ela estava tantos segundos atrás: quanto maior a diferença, mais rápido você perde vida.",
 "생명력 아래의 짙은 빨간 바가 그만큼 몇 초 전의 생명력을 보여 줍니다. 차이가 클수록 빨리 잃고 있는 것입니다.",
 "生命条下的深红条显示这么多秒之前的生命：差距越大，掉血越快。",
 "生命條下的深紅條顯示這麼多秒之前的生命：差距越大，掉血越快。")
add("secondsFmt", "%d s", "%d s", "%d с", "%d s", "%d s", "%d s", "%d초", "%d 秒", "%d 秒")
add("optThreat", "Aggro warning", "Aggro-Warnung", "Предупреждение об агро", "Aviso de amenaza", "Alerte de menace", "Aviso de aggro", "어그로 경고", "仇恨警告", "仇恨警告")
add("tipThreat",
 "In a group: an icon left of the bar when a mob is on you (not for tanks). Tanks: when your target is not on you.",
 "In der Gruppe: ein Symbol links der Leiste, wenn ein Gegner dich angreift (nicht für Tanks). Tanks: wenn dein Ziel nicht dich angreift.",
 "В группе: значок слева от полосы, когда моб бьёт тебя (не для танков). Танкам — когда твоя цель бьёт не тебя.",
 "En grupo: un icono a la izquierda de la barra cuando un enemigo te ataca (no para tanques). Tanques: cuando tu objetivo no te ataca a ti.",
 "En groupe : une icône à gauche de la barre quand un ennemi te frappe (pas pour les tanks). Tanks : quand ta cible ne te frappe pas.",
 "Em grupo: um ícone à esquerda da barra quando um inimigo está em você (não para tanques). Tanques: quando seu alvo não está em você.",
 "파티에서: 적이 나를 공격하면 바 왼쪽에 아이콘 (방어 담당 제외). 방어 담당: 내 대상이 나를 공격하지 않을 때.",
 "队伍中：有怪打你时在生命条左侧显示图标（坦克除外）。坦克：你的目标没在打你时。",
 "隊伍中：有怪打你時在生命條左側顯示圖示（坦克除外）。坦克：你的目標沒在打你時。")
add("optProfile", "Profile", "Profil", "Профиль", "Perfil", "Profil", "Perfil", "프로필", "配置", "設定檔")
add("tipProfile",
 "Shared: the settings all characters use. Own: a copy of Shared only for this character; kept when you switch back.",
 "Gemeinsam: die Einstellungen aller Charaktere. Eigenes: eine Kopie von Gemeinsam nur für diesen Charakter; bleibt erhalten, wenn du zurückwechselst.",
 "Общий — настройки для всех персонажей. Свой — копия общего только для этого персонажа; сохраняется, если вернёшься на общий.",
 "Compartido: los ajustes que usan todos los personajes. Propio: una copia del compartido solo para este personaje; se conserva si vuelves al compartido.",
 "Partagé : les réglages de tous les personnages. Propre : une copie du partagé pour ce personnage seul ; conservée si tu reviens au partagé.",
 "Compartilhado: as configurações de todos os personagens. Próprio: uma cópia do compartilhado só para este personagem; é mantida se você voltar.",
 "공용: 모든 캐릭터가 쓰는 설정. 전용: 이 캐릭터만 쓰는 공용 설정의 복사본, 공용으로 돌아가도 남아 있습니다.",
 "共享：所有角色使用的设置。专用：仅此角色使用的共享设置副本；切回共享后仍保留。",
 "共用：所有角色使用的設定。專用：僅此角色使用的共用設定副本；切回共用後仍保留。")
add("profSharedName", "Shared", "Gemeinsam", "Общий", "Compartido", "Partagé", "Compartilhado", "공용", "共享", "共用")
add("profOwnName", "Own (this character)", "Eigenes (dieser Charakter)", "Свой (этот персонаж)", "Propio (este personaje)", "Propre (ce personnage)", "Próprio (este personagem)", "전용 (이 캐릭터)", "专用（此角色）", "專用（此角色）")
add("btnResetPos", "Reset position", "Position zurücksetzen", "Сбросить позицию", "Restablecer posición", "Réinitialiser la position", "Redefinir posição", "위치 초기화", "重置位置", "重置位置")
add("tipResetPos", "The frame back to its default place.", "Den Rahmen zurück an den Standardplatz.", "Вернуть рамку на место по умолчанию.", "Devuelve el marco a su sitio por defecto.", "Remet le cadre à sa place par défaut.", "Devolve o quadro ao lugar padrão.", "프레임을 기본 위치로 되돌립니다.", "框体回到默认位置。", "框架回到預設位置。")
add("btnClose", "Close", "Schließen", "Закрыть", "Cerrar", "Fermer", "Fechar", "닫기", "关闭", "關閉")
add("tipClose", "Close the settings (Esc also works).", "Einstellungen schließen (Esc geht auch).", "Закрыть настройки (можно и Esc).", "Cerrar los ajustes (Esc también sirve).", "Fermer les réglages (Échap marche aussi).", "Fechar as configurações (Esc também funciona).", "설정 닫기 (Esc 키도 됩니다).", "关闭设置（Esc 也可以）。", "關閉設定（Esc 也可以）。")
add("btnOpen", "Open settings", "Einstellungen öffnen", "Открыть настройки", "Abrir ajustes", "Ouvrir les réglages", "Abrir configurações", "설정 열기", "打开设置", "開啟設定")
add("tipOpen",
 "Opens the Full Health Forever settings window (also /fhf config).",
 "Öffnet das Einstellungsfenster von Full Health Forever (auch /fhf config).",
 "Открывает окно настроек Full Health Forever (также /fhf config).",
 "Abre la ventana de ajustes de Full Health Forever (también /fhf config).",
 "Ouvre la fenêtre des réglages de Full Health Forever (aussi /fhf config).",
 "Abre a janela de configurações do Full Health Forever (também /fhf config).",
 "Full Health Forever 설정 창을 엽니다 (/fhf config 도 됨).",
 "打开 Full Health Forever 设置窗口（也可 /fhf config）。",
 "開啟 Full Health Forever 設定視窗（也可 /fhf config）。")
add("firstRun",
 "Full Health Forever: your healthstone, potion, bandage or defensive lights up only in real danger. Move the frame: /fhf unlock. Settings: /fhf",
 "Full Health Forever: Gesundheitsstein, Trank, Verband oder Verteidigung leuchten nur bei echter Gefahr. Rahmen verschieben: /fhf unlock. Einstellungen: /fhf",
 "Full Health Forever: камень здоровья, зелье, бинт или защитная способность загораются только при настоящей опасности. Подвинуть рамку: /fhf unlock. Настройки: /fhf",
 "Full Health Forever: tu piedra de salud, poción, venda o defensa solo se ilumina ante un peligro real. Mover el marco: /fhf unlock. Ajustes: /fhf",
 "Full Health Forever : ta pierre de soins, ta potion, ton bandage ou ta défense ne s'allume qu'en cas de vrai danger. Déplacer le cadre : /fhf unlock. Réglages : /fhf",
 "Full Health Forever: sua pedra de vida, poção, atadura ou defesa só acende em perigo real. Mover o quadro: /fhf unlock. Configurações: /fhf",
 "Full Health Forever: 생명석, 물약, 붕대, 방어 기술은 정말 위험할 때만 켜집니다. 프레임 이동: /fhf unlock. 설정: /fhf",
 "Full Health Forever：治疗石、药水、绷带或防御技能只在真正危险时亮起。移动框体：/fhf unlock。设置：/fhf",
 "Full Health Forever：治療石、藥水、繃帶或防禦技能只在真正危險時亮起。移動框架：/fhf unlock。設定：/fhf")
add("loaded",
 "v%s loaded. /fhf opens the settings.",
 "v%s geladen. /fhf öffnet die Einstellungen.",
 "v%s загружен. /fhf — настройки.",
 "v%s cargado. /fhf abre los ajustes.",
 "v%s chargé. /fhf ouvre les réglages.",
 "v%s carregado. /fhf abre as configurações.",
 "v%s 로드됨. /fhf 로 설정을 엽니다.",
 "v%s 已加载。输入 /fhf 打开设置。",
 "v%s 已載入。輸入 /fhf 開啟設定。")
add("helpSelftest",
 "/fhf selftest - tries every setting for a moment and lists errors (for bug reports)",
 "/fhf selftest - probiert jede Einstellung kurz aus und listet Fehler (für Fehlerberichte)",
 "/fhf selftest — на мгновение пробует каждую настройку и выводит ошибки (для отчётов об ошибках)",
 "/fhf selftest - prueba cada ajuste un momento y lista los errores (para informes de errores)",
 "/fhf selftest - essaie chaque réglage un instant et liste les erreurs (pour les rapports de bug)",
 "/fhf selftest - testa cada configuração por um instante e lista os erros (para relatórios de bugs)",
 "/fhf selftest - 모든 설정을 잠깐씩 시험하고 오류를 보여 줍니다 (버그 신고용)",
 "/fhf selftest - 逐一短暂试用每个设置并列出错误（用于报告问题）",
 "/fhf selftest - 逐一短暫試用每個設定並列出錯誤（用於回報問題）")
add("helpNews", "/fhf news - what's new in this version", "/fhf news - Neues in dieser Version", "/fhf news — что нового в этой версии", "/fhf news - novedades de esta versión", "/fhf news - nouveautés de cette version", "/fhf news - novidades desta versão", "/fhf news - 이 버전의 새 기능", "/fhf news - 本版本的新内容", "/fhf news - 本版本的新內容")
add("sizeReset", "Sizes back to the defaults.", "Größen auf Standard zurückgesetzt.", "Размеры сброшены на стандартные.", "Tamaños restablecidos.", "Tailles réinitialisées.", "Tamanhos redefinidos.", "크기를 기본값으로 되돌렸습니다.", "大小已恢复默认。", "大小已恢復預設。")
add("scaleNow",
 "Frame size: %d %% (/fhf scale 50-200)",
 "Rahmengröße: %d %% (/fhf scale 50-200)",
 "Размер рамки: %d %% (/fhf scale 50-200)",
 "Tamaño del marco: %d %% (/fhf scale 50-200)",
 "Taille du cadre : %d %% (/fhf scale 50-200)",
 "Tamanho do quadro: %d %% (/fhf scale 50-200)",
 "프레임 크기: %d %% (/fhf scale 50-200)",
 "框体大小：%d %%（/fhf scale 50-200）",
 "框架大小：%d %%（/fhf scale 50-200）")
add("secPlacement", "Placement", "Platzierung", "Размещение", "Colocación", "Placement", "Posicionamento", "위치와 이동", "摆放", "擺放")
add("secShow", "When to show", "Wann anzeigen", "Когда показывать", "Cuándo mostrar", "Quand afficher", "Quando mostrar", "표시할 때", "何时显示", "何時顯示")
add("optOnTop", "Above other frames", "Über anderen Fenstern", "Поверх других окон", "Sobre otras ventanas", "Au-dessus des autres fenêtres", "Acima de outras janelas", "다른 창 위에 표시", "显示在其他窗口之上", "顯示在其他視窗之上")
add("tipOnTop",
 "Draws the icons and the bar above other addons' frames, for example a unit frame you put the bar on. Off: the normal layer.",
 "Zeichnet Symbole und Leiste über den Fenstern anderer Addons, zum Beispiel über einem Einheitenfenster, auf das du die Leiste legst. Aus: die normale Ebene.",
 "Рисует иконки и полосу поверх окон других аддонов, например поверх рамки персонажа, на которую ты положил полосу. Выключено: обычный слой.",
 "Dibuja los iconos y la barra sobre las ventanas de otros addons, por ejemplo un marco de unidad sobre el que pones la barra. Desactivado: la capa normal.",
 "Dessine les icônes et la barre au-dessus des fenêtres d'autres addons, par exemple un cadre d'unité sur lequel tu poses la barre. Désactivé : la couche normale.",
 "Desenha os ícones e a barra acima das janelas de outros addons, por exemplo um quadro de unidade onde você põe a barra. Desligado: a camada normal.",
 "아이콘과 바를 다른 애드온의 창 위에 그립니다. 예: 바를 올려 둔 유닛 프레임. 끄면 보통 레이어입니다.",
 "将图标和生命条显示在其他插件窗口之上，例如你放置生命条的单位框体。关闭：普通层级。",
 "將圖示和生命條顯示在其他插件視窗之上，例如你放置生命條的單位框架。關閉：普通層級。")
add("optIconGap", "Icon spacing", "Symbolabstand", "Отступ между иконками", "Separación de iconos", "Espacement des icônes", "Espaço entre ícones", "아이콘 간격", "图标间距", "圖示間距")
add("tipIconGap", "Space between the icons.", "Abstand zwischen den Symbolen.", "Расстояние между иконками.", "Espacio entre los iconos.", "Espace entre les icônes.", "Espaço entre os ícones.", "아이콘 사이 간격.", "图标之间的间距。", "圖示之間的間距。")
add("optBarPos", "Position", "Position", "Положение", "Posición", "Position", "Posição", "위치", "位置", "位置")
add("tipBarPos", "Where the health bar sits next to the icons.", "Wo die Gesundheitsleiste neben den Symbolen sitzt.", "С какой стороны от иконок стоит полоса здоровья.", "Dónde se coloca la barra de salud junto a los iconos.", "Où se place la barre de santé à côté des icônes.", "Onde a barra de vida fica ao lado dos ícones.", "아이콘 옆 생명력 바의 위치.", "生命条在图标旁的位置。", "生命條在圖示旁的位置。")
add("barBelow", "Below the icons", "Unter den Symbolen", "Под иконками", "Debajo de los iconos", "Sous les icônes", "Abaixo dos ícones", "아이콘 아래", "图标下方", "圖示下方")
add("barAbove", "Above the icons", "Über den Symbolen", "Над иконками", "Encima de los iconos", "Au-dessus des icônes", "Acima dos ícones", "아이콘 위", "图标上方", "圖示上方")
add("optBarStyle", "Style", "Stil", "Стиль", "Estilo", "Style", "Estilo", "스타일", "样式", "樣式")
add("tipBarStyle", "Full bar: with a dark outline and shadow. No border: the bar alone, for example over a unit frame.", "Volle Leiste: mit dunklem Rahmen und Schatten. Ohne Rahmen: nur die Leiste, zum Beispiel über einem Einheitenfenster.", "Полная: с тёмной рамкой и тенью. Без рамки: только полоса, например поверх рамки персонажа.", "Barra completa: con borde oscuro y sombra. Sin borde: solo la barra, por ejemplo sobre un marco de unidad.", "Barre complète : avec bordure sombre et ombre. Sans bordure : la barre seule, par exemple sur un cadre d'unité.", "Barra completa: com borda escura e sombra. Sem borda: só a barra, por exemplo sobre um quadro de unidade.", "전체 바: 어두운 테두리와 그림자 포함. 테두리 없음: 바만, 예를 들어 유닛 프레임 위에.", "完整生命条：带深色边框和阴影。无边框：只有生命条，例如放在单位框体上。", "完整生命條：帶深色邊框和陰影。無邊框：只有生命條，例如放在單位框架上。")
add("bsFull", "Full bar", "Volle Leiste", "Полная полоса", "Barra completa", "Barre complète", "Barra completa", "전체 바", "完整生命条", "完整生命條")
add("bsPlain", "Full bar, no border", "Volle Leiste ohne Rahmen", "Полная без рамки", "Barra completa sin borde", "Barre complète sans bordure", "Barra completa sem borda", "전체 바(테두리 없음)", "完整生命条（无边框）", "完整生命條（無邊框）")
add("optMarks",
 "Markers on the bar",
 "Marken auf der Leiste",
 "Отметки на полосе",
 "Marcas en la barra",
 "Repères sur la barre",
 "Marcas na barra",
 "바의 표시선",
 "生命条上的标记",
 "生命條上的標記")
add("tipMarks",
 "Which markers the bar shows. All: a thick marker at the line where the icons light up now, a thin one at the other line (with or without a mob on you). Only the one in use: the thick marker. None: the bar without markers.",
 "Welche Marken die Leiste zeigt. Alle: eine dicke Marke an der Linie, an der die Symbole jetzt aufleuchten, eine dünne an der anderen Linie (mit oder ohne Gegner auf dir). Nur die aktive: die dicke Marke. Keine: die Leiste ohne Marken.",
 "Какие отметки показывает полоса. Все: толстая на линии, где иконки загораются сейчас, тонкая на другой линии (с мобом на тебе или без). Только текущая: толстая. Нет: полоса без отметок.",
 "Qué marcas muestra la barra. Todas: una marca gruesa en la línea donde los iconos se iluminan ahora y una fina en la otra línea (con o sin un enemigo sobre ti). Solo la actual: la marca gruesa. Ninguna: la barra sin marcas.",
 "Quels repères la barre affiche. Tous : un repère épais à la ligne où les icônes s'allument maintenant, un fin à l'autre ligne (avec ou sans monstre sur toi). Seulement l'actuel : le repère épais. Aucun : la barre sans repères.",
 "Quais marcas a barra mostra. Todas: uma marca grossa na linha onde os ícones acendem agora e uma fina na outra linha (com ou sem um monstro em você). Só a atual: a marca grossa. Nenhuma: a barra sem marcas.",
 "바에 어떤 표시선을 보일지. 전부: 지금 아이콘이 켜지는 기준선에 굵은 선, 다른 기준선(몹이 나를 노릴 때/아닐 때)에 가는 선. 현재 것만: 굵은 선. 없음: 표시선 없는 바.",
 "生命条显示哪些标记。全部：图标现在会亮起的那条线是粗标记，另一条线（有或没有怪物打你时）是细标记。只显示当前：粗标记。无：没有标记。",
 "生命條顯示哪些標記。全部：圖示現在會亮起的那條線是粗標記，另一條線（有或沒有怪物打你時）是細標記。只顯示目前：粗標記。無：沒有標記。")
add("marksAll",
 "All",
 "Alle",
 "Все",
 "Todas",
 "Tous",
 "Todas",
 "전부",
 "全部",
 "全部")
add("marksMain",
 "Only the one in use",
 "Nur die aktive",
 "Только текущая",
 "Solo la actual",
 "Seulement l'actuel",
 "Só a atual",
 "현재 것만",
 "只显示当前",
 "只顯示目前")
add("marksNone",
 "None",
 "Keine",
 "Нет",
 "Ninguna",
 "Aucun",
 "Nenhuma",
 "없음",
 "无",
 "無")
add("optCdShow",
 "Show icons before ready",
 "Symbole vor Bereitschaft zeigen",
 "Показывать иконки до готовности",
 "Mostrar iconos antes de estar listos",
 "Afficher les icônes avant d'être prêtes",
 "Mostrar ícones antes de prontos",
 "준비 전에 아이콘 표시",
 "就绪前显示图标",
 "就緒前顯示圖示")
add("tipCdShow",
 "In danger an icon already shows in the last seconds of its cooldown: grey and counting down like the action bar. Off: only when ready.",
 "Bei Gefahr erscheint ein Symbol schon in den letzten Sekunden seiner Abklingzeit: grau und mit Countdown wie auf der Aktionsleiste. Aus: erst wenn bereit.",
 "При опасности иконка появляется уже в последние секунды кулдауна: серая, с обратным отсчётом, как на панели действий. Выкл: только когда готова.",
 "Con peligro, un icono aparece ya en los últimos segundos de su reutilización: en gris y con cuenta atrás, como en la barra de acción. No: solo cuando está listo.",
 "En danger, une icône apparaît dès les dernières secondes de sa recharge : en gris, avec un compte à rebours comme sur la barre d'action. Non : seulement une fois prête.",
 "Em perigo, um ícone aparece já nos últimos segundos da recarga: em cinza, com contagem regressiva como na barra de ações. Não: só quando pronto.",
 "위험할 때 재사용 대기시간의 마지막 몇 초 동안 아이콘을 회색으로 표시하고, 행동 단축바처럼 남은 시간을 보여 줍니다. 끔: 준비됐을 때만.",
 "危险时，冷却的最后几秒就显示图标：灰色，并像动作条一样倒计时。关：仅在就绪时显示。",
 "危險時，冷卻的最後幾秒就顯示圖示：灰色，並像快捷列一樣倒數。關：僅在就緒時顯示。")
add("cdShowOff",
 "off",
 "aus",
 "выкл",
 "no",
 "non",
 "não",
 "끔",
 "关",
 "關")
add("optFade",
 "Fade the bar to",
 "Leiste ausblenden auf",
 "Гасить полосу до",
 "Atenuar la barra a",
 "Estomper la barre à",
 "Esmaecer a barra para",
 "바를 흐리게",
 "生命条淡出至",
 "生命條淡出至")
add("fadeOff",
 "no fade",
 "nicht ausblenden",
 "не гасить",
 "sin atenuar",
 "pas d'estompage",
 "sem esmaecer",
 "흐리게 안 함",
 "不淡出",
 "不淡出")
add("tipFade",
 "The health bar and its text fade to this opacity (hidden at 0%); when, see the next setting. The icons never fade. While the frame is unlocked the bar is fully shown (to set it up at 0%).",
 "Die Gesundheitsleiste und ihr Text werden bis zu dieser Deckkraft ausgeblendet (unsichtbar bei 0%); wann, steht in der nächsten Einstellung. Die Symbole werden nie ausgeblendet. Solange der Rahmen entsperrt ist, ist die Leiste voll sichtbar (zum Einrichten bei 0%).",
 "Полоса здоровья и её текст гаснут до этой видимости (скрыты при 0%); когда — в следующей настройке. Иконки не гаснут никогда. Пока рамка разблокирована, полоса видна полностью (чтобы настроить её при 0%).",
 "La barra de salud y su texto se atenúan hasta esta opacidad (ocultos con 0%); cuándo, en el ajuste siguiente. Los iconos nunca se atenúan. Con el marco desbloqueado la barra se ve del todo (para ajustarla con 0%).",
 "La barre de santé et son texte s'estompent jusqu'à cette opacité (cachés à 0%) ; quand, voir le réglage suivant. Les icônes ne s'estompent jamais. Tant que le cadre est déverrouillé, la barre reste bien visible (pour la régler à 0%).",
 "A barra de vida e seu texto esmaecem até esta opacidade (escondidos com 0%); quando, veja a próxima configuração. Os ícones nunca esmaecem. Com o quadro desbloqueado a barra aparece por inteiro (para ajustá-la com 0%).",
 "생명력 바와 텍스트가 이 불투명도까지 흐려집니다(0%: 숨김). 언제인지는 다음 설정에서 정합니다. 아이콘은 흐려지지 않습니다. 프레임 잠금을 풀면 바가 완전히 보입니다(0%에서 설정할 때).",
 "生命条及其文字淡出到此不透明度（0%：隐藏）；何时淡出见下一项设置。图标从不淡出。框体解锁时，生命条完全显示（便于在 0% 时调整）。",
 "生命條及其文字淡出到此不透明度（0%：隱藏）；何時淡出見下一項設定。圖示從不淡出。框架解鎖時，生命條完全顯示（便於在 0% 時調整）。")
add("optFadeWhen",
 "When it fades",
 "Wann ausblenden",
 "Когда гаснет",
 "Cuándo se atenúa",
 "Quand estomper",
 "Quando esmaecer",
 "흐려지는 때",
 "何时淡出",
 "何時淡出")
add("tipFadeWhen",
 "At full health: the bar fades while your health is full and is back as soon as it is not. Also in combat: the same during a fight. After a fight: fades as soon as the fight ends, also with health missing; always fully shown in combat.",
 "Bei voller Gesundheit: die Leiste wird ausgeblendet, solange deine Gesundheit voll ist, und ist wieder da, sobald sie es nicht mehr ist. Auch im Kampf: dasselbe während eines Kampfes. Nach dem Kampf: blendet aus, sobald der Kampf endet, auch mit fehlender Gesundheit; im Kampf immer voll sichtbar.",
 "При полном здоровье: полоса гаснет, пока здоровье полное, и снова видна, как только оно перестаёт быть полным. И в бою: то же во время боя. После боя: гаснет сразу после боя, даже с неполным здоровьем; в бою всегда видна полностью.",
 "Con la salud llena: la barra se atenúa mientras tu salud está llena y vuelve en cuanto deja de estarlo. También en combate: lo mismo durante un combate. Tras el combate: se atenúa en cuanto termina el combate, también con salud que falta; en combate siempre se ve del todo.",
 "Santé pleine : la barre s'estompe tant que ta santé est pleine et revient dès qu'elle ne l'est plus. Aussi en combat : pareil pendant un combat. Après le combat : s'estompe dès la fin du combat, même avec de la santé manquante ; en combat toujours bien visible.",
 "Vida cheia: a barra esmaece enquanto sua vida está cheia e volta assim que deixa de estar. Também em combate: o mesmo durante um combate. Depois do combate: esmaece assim que o combate termina, mesmo com vida faltando; em combate sempre aparece por inteiro.",
 "생명력이 가득할 때: 생명력이 가득한 동안 바가 흐려지고, 가득하지 않게 되면 바로 다시 보입니다. 전투 중에도: 전투 중에도 같습니다. 전투 후: 전투가 끝나면 생명력이 부족해도 바로 흐려지며, 전투 중에는 항상 완전히 보입니다.",
 "生命满时：生命满的时候生命条淡出，一旦不再满立即出现。战斗中也淡出：战斗中同样如此。战斗结束后：战斗一结束就淡出，即使生命不满；战斗中始终完全显示。",
 "生命滿時：生命滿的時候生命條淡出，一旦不再滿立即出現。戰鬥中也淡出：戰鬥中同樣如此。戰鬥結束後：戰鬥一結束就淡出，即使生命不滿；戰鬥中始終完全顯示。")
add("fwFull",
 "At full health",
 "Bei voller Gesundheit",
 "При полном здоровье",
 "Con la salud llena",
 "Santé pleine",
 "Vida cheia",
 "생명력이 가득할 때",
 "生命满时",
 "生命滿時")
add("fwFullCombat",
 "At full health, also in combat",
 "Volle Gesundheit, auch im Kampf",
 "Полное здоровье, и в бою",
 "Salud llena, también en combate",
 "Santé pleine, aussi en combat",
 "Vida cheia, também em combate",
 "가득할 때, 전투 중에도",
 "生命满时，战斗中也淡出",
 "生命滿時，戰鬥中也淡出")
add("fwAfter",
 "After a fight",
 "Nach dem Kampf",
 "После боя",
 "Tras el combate",
 "Après le combat",
 "Depois do combate",
 "전투 후",
 "战斗结束后",
 "戰鬥結束後")
add("optBarColor",
 "Bar color",
 "Leistenfarbe",
 "Цвет полосы",
 "Color de la barra",
 "Couleur de la barre",
 "Cor da barra",
 "바 색상",
 "生命条颜色",
 "生命條顏色")
add("tipBarColor",
 "Color of the health bar's fill.",
 "Farbe der Füllung der Gesundheitsleiste.",
 "Цвет заливки полосы здоровья.",
 "Color del relleno de la barra de salud.",
 "Couleur du remplissage de la barre de santé.",
 "Cor do preenchimento da barra de vida.",
 "생명력 바 채우기 색.",
 "生命条的填充颜色。",
 "生命條的填充顏色。")
add("col_green",
 "Health green",
 "Gesundheitsgrün",
 "Зелёный здоровья",
 "Verde de salud",
 "Vert de santé",
 "Verde de vida",
 "생명력 초록",
 "生命绿",
 "生命綠")
add("col_light",
 "Light green",
 "Hellgrün",
 "Светло-зелёный",
 "Verde claro",
 "Vert clair",
 "Verde claro",
 "연두",
 "浅绿",
 "淺綠")
add("col_gold",
 "Gold",
 "Gold",
 "Золотой",
 "Dorado",
 "Doré",
 "Dourado",
 "금색",
 "金色",
 "金色")
add("col_purple",
 "Purple",
 "Lila",
 "Фиолетовый",
 "Morado",
 "Violet",
 "Roxo",
 "보라",
 "紫色",
 "紫色")
add("optBarThick", "Bar thickness", "Leistendicke", "Толщина полосы", "Grosor de la barra", "Épaisseur de la barre", "Espessura da barra", "바 두께", "生命条粗细", "生命條粗細")
add("tipBarThick", "Thickness of the health bar.", "Dicke der Gesundheitsleiste.", "Толщина полосы здоровья.", "Grosor de la barra de salud.", "Épaisseur de la barre de santé.", "Espessura da barra de vida.", "생명력 바 두께.", "生命条的粗细。", "生命條的粗細。")
add("optBarLen", "Bar length", "Leistenlänge", "Длина полосы", "Longitud de la barra", "Longueur de la barre", "Comprimento da barra", "바 길이", "生命条长度", "生命條長度")
add("tipBarLen",
 "auto: room for every icon that can appear (at least 3 icons). From auto, ► starts at that length; below the icon size it goes back to auto.",
 "auto: Platz für jedes Symbol, das erscheinen kann (mindestens 3 Symbole). Aus auto beginnt ► bei dieser Länge; unter der Symbolgröße geht es zurück auf auto.",
 "авто: место под все иконки, которые могут появиться (не меньше 3 иконок). Из «авто» кнопка ► начинает с этой длины; меньше размера иконки — снова «авто».",
 "auto: espacio para cada icono que puede aparecer (al menos 3 iconos). Desde auto, ► empieza en esa longitud; por debajo del tamaño de un icono vuelve a auto.",
 "auto : de la place pour chaque icône qui peut apparaître (au moins 3 icônes). Depuis auto, ► part de cette longueur ; sous la taille d'une icône, retour à auto.",
 "auto: espaço para cada ícone que pode aparecer (pelo menos 3 ícones). A partir de auto, ► começa nesse comprimento; abaixo do tamanho de um ícone volta a auto.",
 "자동: 나타날 수 있는 모든 아이콘만큼(최소 3개). 자동에서 ►는 그 길이부터 시작하고, 아이콘 크기보다 작아지면 다시 자동입니다.",
 "自动：为可能出现的每个图标留出空间（至少 3 个）。从自动开始，► 从该长度起步；小于图标大小则回到自动。",
 "自動：為可能出現的每個圖示留出空間（至少 3 個）。從自動開始，► 從該長度起步；小於圖示大小則回到自動。")
add("lenAuto", "auto", "auto", "авто", "auto", "auto", "auto", "자동", "自动", "自動")
add("optTextSize", "Text size", "Textgröße", "Размер текста", "Tamaño del texto", "Taille du texte", "Tamanho do texto", "글자 크기", "文字大小", "文字大小")
add("tipTextSize", "Size of the health text at the bar.", "Größe des Gesundheitstexts an der Leiste.", "Размер текста здоровья у полосы.", "Tamaño del texto de salud junto a la barra.", "Taille du texte de santé à côté de la barre.", "Tamanho do texto de vida junto à barra.", "바 옆 생명력 텍스트의 크기.", "生命条旁生命文字的大小。", "生命條旁生命文字的大小。")
add("shadowOff", "Off", "Aus", "Выключена", "Desactivada", "Désactivée", "Desligada", "끔", "关闭", "關閉")
add("optShowIn", "Show", "Anzeigen", "Показывать", "Mostrar", "Afficher", "Mostrar", "표시", "显示", "顯示")
add("roleAutoIs", "Automatic (%s)", "Automatisch (%s)", "Автоматически (%s)", "Automático (%s)", "Automatique (%s)", "Automático (%s)", "자동 (%s)", "自动（%s）", "自動（%s）")
add("tipTypeValue", "Click the number to type a value: Enter applies it, Esc cancels.", "Klick auf die Zahl, um einen Wert einzutippen: Enter übernimmt ihn, Esc bricht ab.", "Кликни по числу, чтобы ввести значение: Enter применяет, Esc отменяет.", "Haz clic en el número para escribir un valor: Intro lo aplica, Esc cancela.", "Clique sur le nombre pour saisir une valeur : Entrée l'applique, Échap annule.", "Clique no número para digitar um valor: Enter aplica, Esc cancela.", "숫자를 클릭해 값을 입력하세요. Enter는 적용, Esc는 취소.", "点击数字可输入数值：回车确认，Esc 取消。", "點擊數字可輸入數值：Enter 確認，Esc 取消。")
add("yes", "Yes", "Ja", "Да", "Sí", "Oui", "Sim", "예", "是", "是")
add("no", "No", "Nein", "Нет", "No", "Non", "Não", "아니요", "否", "否")
add("tipNo", "Changes nothing.", "Ändert nichts.", "Ничего не меняет.", "No cambia nada.", "Ne change rien.", "Não muda nada.", "아무것도 바꾸지 않습니다.", "不做任何更改。", "不做任何變更。")
add("confirmResetPos", "Move the frame back to its default place?", "Den Rahmen an seinen Standardplatz zurücksetzen?", "Вернуть рамку на место по умолчанию?", "¿Devolver el marco a su lugar predeterminado?", "Remettre le cadre à sa place par défaut ?", "Devolver o quadro ao lugar padrão?", "프레임을 기본 위치로 되돌릴까요?", "将框体移回默认位置？", "將框架移回預設位置？")
add("confirmResetSize", "Set icon size, spacing, bar size and text size back to the defaults?", "Symbolgröße, Abstand, Leistengröße und Textgröße auf die Standardwerte zurücksetzen?", "Вернуть размер и отступ иконок, размер полосы и текста по умолчанию?", "¿Restablecer el tamaño y la separación de los iconos, el tamaño de la barra y del texto?", "Remettre la taille et l'espacement des icônes, la taille de la barre et du texte par défaut ?", "Redefinir tamanho e espaço dos ícones, tamanho da barra e do texto para o padrão?", "아이콘 크기와 간격, 바 크기, 글자 크기를 기본값으로 되돌릴까요?", "将图标大小、间距、生命条和文字大小恢复默认？", "將圖示大小、間距、生命條和文字大小恢復預設？")
add("btnResetSize", "Reset size", "Größe zurücksetzen", "Сбросить размер", "Restablecer tamaño", "Réinitialiser la taille", "Redefinir tamanho", "크기 초기화", "重置大小", "重設大小")
add("tipResetSize", "Icon size, icon spacing, bar thickness, bar length and text size go back to the defaults. Position and the rest stay.", "Symbolgröße, Symbolabstand, Leistendicke, Leistenlänge und Textgröße zurück auf Standard. Position und alles andere bleiben.", "Размер иконок, отступ, толщина и длина полосы и размер текста возвращаются к стандартным. Положение и остальное не меняются.", "El tamaño y la separación de los iconos, el grosor y la longitud de la barra y el tamaño del texto vuelven a los valores por defecto. La posición y lo demás se quedan.", "Taille et espacement des icônes, épaisseur et longueur de la barre et taille du texte reviennent par défaut. La position et le reste ne changent pas.", "Tamanho e espaço dos ícones, espessura e comprimento da barra e tamanho do texto voltam ao padrão. Posição e o resto ficam.", "아이콘 크기와 간격, 바 두께와 길이, 글자 크기가 기본값으로 돌아갑니다. 위치와 나머지는 그대로입니다.", "图标大小、间距、生命条粗细和长度以及文字大小恢复默认。位置和其他设置不变。", "圖示大小、間距、生命條粗細和長度以及文字大小恢復預設。位置和其他設定不變。")
add("optProfiles", "Profiles...", "Profile...", "Профили...", "Perfiles...", "Profils...", "Perfis...", "프로필...", "配置...", "設定檔...")
add("tipProfiles", "Copy the settings of another character, reset the profile in use, or delete the settings of characters you no longer play.", "Einstellungen eines anderen Charakters kopieren, das aktive Profil zurücksetzen oder die Einstellungen von Charakteren löschen, die du nicht mehr spielst.", "Скопировать настройки другого персонажа, сбросить текущий профиль или удалить настройки персонажей, за которых ты больше не играешь.", "Copia los ajustes de otro personaje, restablece el perfil en uso o borra los ajustes de personajes que ya no juegas.", "Copie les réglages d'un autre personnage, réinitialise le profil utilisé ou supprime les réglages de personnages que tu ne joues plus.", "Copie as configurações de outro personagem, redefina o perfil em uso ou apague as de personagens que você não joga mais.", "다른 캐릭터의 설정을 복사하거나, 사용 중인 프로필을 초기화하거나, 더 이상 하지 않는 캐릭터의 설정을 삭제합니다.", "复制其他角色的设置、重置当前配置，或删除不再玩的角色的设置。", "複製其他角色的設定、重設目前設定檔，或刪除不再玩的角色的設定。")
add("profTitle", "Profiles", "Profile", "Профили", "Perfiles", "Profils", "Perfis", "프로필", "配置", "設定檔")
add("profUses", "Settings in use: %s", "Verwendete Einstellungen: %s", "Используемые настройки: %s", "Ajustes en uso: %s", "Réglages utilisés : %s", "Configurações em uso: %s", "사용 중인 설정: %s", "正在使用的设置：%s", "正在使用的設定：%s")
add("profCopyFrom", "Copy settings from", "Einstellungen kopieren von", "Скопировать настройки у", "Copiar ajustes de", "Copier les réglages de", "Copiar configurações de", "설정 복사 원본", "从以下复制设置", "從以下複製設定")
add("profNoOthers", "No other character has its own settings yet.", "Noch kein anderer Charakter hat eigene Einstellungen.", "Своих настроек пока нет ни у одного другого персонажа.", "Ningún otro personaje tiene ajustes propios todavía.", "Aucun autre personnage n'a encore de réglages propres.", "Nenhum outro personagem tem configurações próprias ainda.", "아직 자신만의 설정이 있는 다른 캐릭터가 없습니다.", "还没有其他角色拥有独立设置。", "還沒有其他角色擁有獨立設定。")
add("profDelete", "Delete", "Löschen", "Удалить", "Borrar", "Supprimer", "Apagar", "삭제", "删除", "刪除")
add("profCopy", "Copy", "Kopieren", "Копировать", "Copiar", "Copier", "Copiar", "복사", "复制", "複製")
add("tipProfDelete", "Deletes this character's own settings. At its next login it uses the shared settings.", "Löscht die eigenen Einstellungen dieses Charakters. Beim nächsten Login nutzt er die gemeinsamen.", "Удаляет свои настройки этого персонажа. При следующем входе он будет на общих.", "Borra los ajustes propios de este personaje. En su próximo inicio de sesión usará los compartidos.", "Supprime les réglages propres de ce personnage. À sa prochaine connexion, il utilise les réglages communs.", "Apaga as configurações próprias deste personagem. No próximo login ele usa as compartilhadas.", "이 캐릭터만의 설정을 삭제합니다. 다음 접속 때 공용 설정을 씁니다.", "删除该角色的独立设置。下次登录时它会使用共享设置。", "刪除該角色的獨立設定。下次登入時它會使用共用設定。")
add("tipProfCopy", "This character gets its own settings as a copy of these. Its current own settings are replaced; Undo brings them back.", "Dieser Charakter bekommt eigene Einstellungen als Kopie von diesen. Seine bisherigen eigenen Einstellungen werden ersetzt; Rückgängig holt sie zurück.", "Этот персонаж получает свои настройки — копию этих. Его прежние свои настройки заменяются; «Отменить» вернёт их.", "Este personaje recibe ajustes propios como copia de estos. Sus ajustes propios actuales se reemplazan; Deshacer los recupera.", "Ce personnage reçoit des réglages propres, copie de ceux-ci. Ses réglages propres actuels sont remplacés ; Annuler les rétablit.", "Este personagem recebe configurações próprias como cópia destas. As atuais são substituídas; Desfazer as traz de volta.", "이 캐릭터가 이 설정을 복사해 자신만의 설정으로 씁니다. 지금 설정은 바뀌며 되돌리기로 복구할 수 있습니다.", "该角色获得这些设置的副本作为独立设置。其当前独立设置会被替换；撤销可恢复。", "該角色獲得這些設定的副本作為獨立設定。其目前獨立設定會被取代；復原可恢復。")
add("btnProfReset", "Reset to defaults", "Auf Standard zurücksetzen", "Сбросить на стандартные", "Valores por defecto", "Valeurs par défaut", "Restaurar padrão", "기본값으로 초기화", "恢复默认设置", "恢復預設設定")
add("tipProfReset", "Puts every setting of the profile in use back to the defaults. The language stays.", "Setzt alle Einstellungen des aktiven Profils auf die Standardwerte zurück. Die Sprache bleibt.", "Возвращает все настройки текущего профиля к стандартным. Язык остаётся.", "Devuelve todos los ajustes del perfil en uso a los valores por defecto. El idioma se queda.", "Remet tous les réglages du profil utilisé par défaut. La langue reste.", "Volta todas as configurações do perfil em uso ao padrão. O idioma fica.", "사용 중인 프로필의 모든 설정을 기본값으로 되돌립니다. 언어는 그대로입니다.", "将当前配置的所有设置恢复默认。语言不变。", "將目前設定檔的所有設定恢復預設。語言不變。")
add("profUndo", "Undo", "Rückgängig", "Отменить", "Deshacer", "Annuler", "Desfazer", "되돌리기", "撤销", "復原")
add("tipProfUndo", "Takes back the last copy, reset or delete. Works until you log out or reload.", "Nimmt das letzte Kopieren, Zurücksetzen oder Löschen zurück. Geht bis zum Ausloggen oder Neuladen.", "Отменяет последнее копирование, сброс или удаление. Работает до выхода из игры или /reload.", "Deshace la última copia, restablecimiento o borrado. Funciona hasta que cierres sesión o recargues.", "Annule la dernière copie, réinitialisation ou suppression. Possible jusqu'à la déconnexion ou au rechargement.", "Desfaz a última cópia, redefinição ou exclusão. Funciona até você sair ou recarregar.", "마지막 복사, 초기화, 삭제를 되돌립니다. 접속 종료나 재시작 전까지 가능합니다.", "撤销上一次复制、重置或删除。在退出或重载前有效。", "復原上一次複製、重設或刪除。在登出或重載前有效。")
add("profConfirmReset", "Reset this character's own settings to the defaults?", "Die eigenen Einstellungen dieses Charakters auf die Standardwerte zurücksetzen?", "Сбросить свои настройки этого персонажа к стандартным?", "¿Restablecer los ajustes propios de este personaje a los valores por defecto?", "Remettre les réglages propres de ce personnage aux valeurs par défaut ?", "Redefinir as configurações próprias deste personagem para o padrão?", "이 캐릭터만의 설정을 기본값으로 초기화할까요?", "将该角色的独立设置恢复默认？", "將該角色的獨立設定恢復預設？")
add("profConfirmResetShared", "Reset the shared settings to the defaults? This changes every character that uses them.", "Die gemeinsamen Einstellungen auf die Standardwerte zurücksetzen? Das ändert jeden Charakter, der sie nutzt.", "Сбросить общие настройки к стандартным? Это изменит всех персонажей, которые их используют.", "¿Restablecer los ajustes compartidos? Esto cambia a todos los personajes que los usan.", "Remettre les réglages communs par défaut ? Cela change chaque personnage qui les utilise.", "Redefinir as configurações compartilhadas? Isso muda todos os personagens que as usam.", "공용 설정을 기본값으로 초기화할까요? 공용 설정을 쓰는 모든 캐릭터가 바뀝니다.", "将共享设置恢复默认？这会改变所有使用它的角色。", "將共用設定恢復預設？這會改變所有使用它的角色。")
add("profConfirmDelete", "Delete the own settings of %s?", "Die eigenen Einstellungen von %s löschen?", "Удалить свои настройки %s?", "¿Borrar los ajustes propios de %s?", "Supprimer les réglages propres de %s ?", "Apagar as configurações próprias de %s?", "%s의 자신만의 설정을 삭제할까요?", "删除 %s 的独立设置？", "刪除 %s 的獨立設定？")
add("profConfirmCopy", "Replace this character's settings with those of %s?", "Die Einstellungen dieses Charakters durch die von %s ersetzen?", "Заменить настройки этого персонажа настройками %s?", "¿Reemplazar los ajustes de este personaje por los de %s?", "Remplacer les réglages de ce personnage par ceux de %s ?", "Substituir as configurações deste personagem pelas de %s?", "이 캐릭터의 설정을 %s의 설정으로 바꿀까요?", "用 %s 的设置替换该角色的设置？", "用 %s 的設定取代該角色的設定？")
add("profInfo", "level %d, %s", "Stufe %d, %s", "уровень %d, %s", "nivel %d, %s", "niveau %d, %s", "nível %d, %s", "레벨 %d, %s", "等级 %d，%s", "等級 %d，%s")
add("seenToday", "today", "heute", "сегодня", "hoy", "aujourd'hui", "hoje", "오늘", "今天", "今天")
add("seenDays", "%d days ago", "vor %d Tagen", "%d дн. назад", "hace %d días", "il y a %d jours", "há %d dias", "%d일 전", "%d 天前", "%d 天前")
add("optShowNews", "Show what's new after an update", "Neues nach einem Update zeigen", "Показывать новое после обновления", "Mostrar novedades tras una actualización", "Afficher les nouveautés après une mise à jour", "Mostrar novidades após uma atualização", "업데이트 후 새 기능 보기", "更新后显示新内容", "更新後顯示新內容")
add("tipShowNews", "After an update with something new, a short window lists it once, out of combat. /fhf news shows it again.", "Nach einem Update mit Neuem zeigt ein kurzes Fenster es einmal, außerhalb des Kampfes. /fhf news zeigt es erneut.", "После обновления с новыми функциями один раз, вне боя, открывается короткое окно о них. /fhf news покажет его снова.", "Tras una actualización con novedades, una ventana corta las muestra una vez, fuera de combate. /fhf news la vuelve a mostrar.", "Après une mise à jour avec du nouveau, une petite fenêtre le montre une fois, hors combat. /fhf news la rouvre.", "Após uma atualização com novidades, uma janela curta as mostra uma vez, fora de combate. /fhf news mostra de novo.", "새 기능이 있는 업데이트 후 전투 밖에서 한 번 짧은 창으로 알려 줍니다. /fhf news 로 다시 볼 수 있습니다.", "有新内容的更新后，会在战斗外显示一次简短窗口。/fhf news 可再次查看。", "有新內容的更新後，會在戰鬥外顯示一次簡短視窗。/fhf news 可再次查看。")
add("newsTitle", "Full Health Forever %s: what's new", "Full Health Forever %s: Neu", "Full Health Forever %s: что нового", "Full Health Forever %s: novedades", "Full Health Forever %s : nouveautés", "Full Health Forever %s: novidades", "Full Health Forever %s: 새 기능", "Full Health Forever %s：新内容", "Full Health Forever %s：新內容")
add("newsSettings", "Open settings", "Einstellungen öffnen", "Открыть настройки", "Abrir ajustes", "Ouvrir les réglages", "Abrir configurações", "설정 열기", "打开设置", "開啟設定")
add("tipNewsSettings", "Opens the settings, where the new options are.", "Öffnet die Einstellungen mit den neuen Optionen.", "Открывает настройки, где новые пункты.", "Abre los ajustes, donde están las nuevas opciones.", "Ouvre les réglages, où se trouvent les nouvelles options.", "Abre as configurações, onde estão as novas opções.", "새 옵션이 있는 설정을 엽니다.", "打开设置，新选项在那里。", "開啟設定，新選項在那裡。")
add("newsOk", "OK", "OK", "ОК", "Aceptar", "OK", "OK", "확인", "确定", "確定")
add("tipNewsOk", "Closes this window. It does not come back for this version.", "Schließt dieses Fenster. Für diese Version kommt es nicht wieder.", "Закрывает окно. Для этой версии оно больше не появится.", "Cierra esta ventana. No vuelve a salir en esta versión.", "Ferme cette fenêtre. Elle ne revient pas pour cette version.", "Fecha esta janela. Ela não volta nesta versão.", "이 창을 닫습니다. 이 버전에서는 다시 나오지 않습니다.", "关闭此窗口。此版本不会再出现。", "關閉此視窗。此版本不會再出現。")
add("newsNone", "Nothing new to show for this version.", "Für diese Version gibt es nichts Neues zu zeigen.", "Для этой версии нового нечего показать.", "No hay novedades que mostrar en esta versión.", "Rien de nouveau à afficher pour cette version.", "Nada novo para mostrar nesta versão.", "이 버전에는 보여 줄 새 기능이 없습니다.", "此版本没有可显示的新内容。", "此版本沒有可顯示的新內容。")
add("news018a",
 "The addon also loads on the WoW Forever 1.60.2 test server (PTR) and is no longer marked out of date there. Its name in the addon list is red, like the FHF in the chat.",
 "Das Addon lädt auch auf dem WoW-Forever-Testserver 1.60.2 (PTR) und gilt dort nicht mehr als veraltet. Sein Name in der Addon-Liste ist rot, wie das FHF im Chat.",
 "Аддон загружается и на тестовом сервере WoW Forever 1.60.2 (PTR) и больше не помечен там как устаревший. Его название в списке модификаций красное, как FHF в чате.",
 "El addon también carga en el servidor de pruebas 1.60.2 de WoW Forever (PTR) y ya no aparece allí como desactualizado. Su nombre en la lista de addons es rojo, como el FHF del chat.",
 "L'addon se charge aussi sur le serveur de test 1.60.2 de WoW Forever (PTR) et n'y est plus marqué comme périmé. Son nom dans la liste des addons est rouge, comme le FHF du chat.",
 "O addon também carrega no servidor de testes 1.60.2 do WoW Forever (PTR) e não aparece mais como desatualizado lá. O nome na lista de addons é vermelho, como o FHF no chat.",
 "애드온이 WoW Forever 1.60.2 테스트 서버(PTR)에서도 불러와지며, 그곳에서 더 이상 오래된 애드온으로 표시되지 않습니다. 애드온 목록의 이름은 채팅의 FHF처럼 빨간색입니다.",
 "插件也能在 WoW Forever 1.60.2 测试服（PTR）上加载，并且在那里不再被标记为过期。插件列表中的名称是红色的，和聊天中的 FHF 一样。",
 "插件也能在 WoW Forever 1.60.2 測試伺服器（PTR）上載入，且在那裡不再被標示為過期。插件列表中的名稱是紅色的，和聊天中的 FHF 一樣。")
add("news014a",
 "The look of the Forever family: the bar and the icons now look like Full Mana Forever's mana bar, with the bar under the icons and its length following them.",
 "Der Look der Forever-Familie: Leiste und Symbole sehen jetzt aus wie die Manaleiste von Full Mana Forever, die Leiste unter den Symbolen, ihre Länge passt sich ihnen an.",
 "Вид семьи Forever: полоса и иконки теперь как полоса маны Full Mana Forever, полоса под иконками, её длина подстраивается под них.",
 "El aspecto de la familia Forever: la barra y los iconos ahora se ven como la barra de maná de Full Mana Forever, con la barra bajo los iconos y su longitud ajustada a ellos.",
 "Le style de la famille Forever : la barre et les icônes ressemblent maintenant à la barre de mana de Full Mana Forever, la barre sous les icônes, sa longueur suit les icônes.",
 "O visual da família Forever: a barra e os ícones agora parecem a barra de mana do Full Mana Forever, com a barra sob os ícones e o comprimento acompanhando-os.",
 "Forever 패밀리의 모습: 바와 아이콘이 이제 Full Mana Forever의 마나 바처럼 보이며, 바는 아이콘 아래에 있고 길이는 아이콘에 맞춰집니다.",
 "Forever 系列的外观：生命条和图标现在与 Full Mana Forever 的法力条一致，生命条在图标下方，长度随图标变化。",
 "Forever 系列的外觀：生命條和圖示現在與 Full Mana Forever 的法力條一致，生命條在圖示下方，長度隨圖示變化。")
add("news014b",
 "Unlock the frame to see everything lit up, and place it. The bar now shows out of combat too (Show only in combat brings the old way back).",
 "Entsperre den Rahmen, um alles leuchtend zu sehen und ihn zu platzieren. Die Leiste zeigt sich jetzt auch außerhalb des Kampfes (Nur im Kampf zeigen bringt das alte Verhalten zurück).",
 "Разблокируй рамку, чтобы увидеть всё горящим и поставить её на место. Полоса теперь видна и вне боя («Показывать только в бою» вернёт как было).",
 "Desbloquea el marco para ver todo iluminado y colocarlo. La barra ahora también se ve fuera de combate (Mostrar solo en combate devuelve lo anterior).",
 "Déverrouille le cadre pour tout voir allumé et le placer. La barre s'affiche maintenant aussi hors combat (Afficher seulement en combat rétablit l'ancien fonctionnement).",
 "Destrave o quadro para ver tudo aceso e posicioná-lo. A barra agora aparece também fora de combate (Mostrar só em combate volta ao jeito antigo).",
 "프레임 잠금을 풀면 모든 것이 켜진 모습을 보고 위치를 정할 수 있습니다. 이제 바는 전투 밖에서도 보입니다 (전투 중에만 표시로 예전처럼 할 수 있음).",
 "解锁框体即可看到全部亮起的样子并摆放位置。生命条现在战斗外也显示（“仅在战斗中显示”可恢复旧方式）。",
 "解鎖框架即可看到全部亮起的樣子並擺放位置。生命條現在戰鬥外也顯示（「僅在戰鬥中顯示」可恢復舊方式）。")
add("news014c",
 "New settings: Above other frames, icon spacing, bar style and text size; profiles window, Reset size and typed values (click a number).",
 "Neue Einstellungen: Über anderen Fenstern, Symbolabstand, Leistenstil und Textgröße; Profilfenster, Größe zurücksetzen und eingetippte Werte (Klick auf eine Zahl).",
 "Новые настройки: «Поверх других окон», отступ иконок, стиль полосы и размер текста; окно профилей, «Сбросить размер» и ввод чисел (клик по числу).",
 "Nuevos ajustes: Sobre otras ventanas, separación de iconos, estilo de la barra y tamaño del texto; ventana de perfiles, Restablecer tamaño y valores escritos (clic en un número).",
 "Nouveaux réglages : Au-dessus des autres fenêtres, espacement des icônes, style de la barre et taille du texte ; fenêtre des profils, Réinitialiser la taille et valeurs saisies (clic sur un nombre).",
 "Novas configurações: Acima de outras janelas, espaço entre ícones, estilo da barra e tamanho do texto; janela de perfis, Redefinir tamanho e valores digitados (clique num número).",
 "새 설정: 다른 창 위에 표시, 아이콘 간격, 바 스타일, 글자 크기. 프로필 창, 크기 초기화, 숫자 직접 입력 (숫자 클릭).",
 "新设置：显示在其他窗口之上、图标间距、生命条样式和文字大小；配置窗口、重置大小和直接输入数值（点击数字）。",
 "新設定：顯示在其他視窗之上、圖示間距、生命條樣式和文字大小；設定檔視窗、重設大小和直接輸入數值（點擊數字）。")

LANGS = ["enUS", "deDE", "ruRU", "esES", "frFR", "ptBR", "koKR", "zhCN", "zhTW"]
def q(s):
    return '"' + s.replace('\\', '\\\\').replace('"', '\\"') + '"'
out = []
out.append('''local _, ns = ...

-- Every text the addon shows itself. Technical output of /fhf status stays English on purpose
-- (bug reports). esMX falls back to esES.
local strings = {}
''')
for lang in LANGS:
    out.append("strings.%s = {" % lang)
    for k in KEYS:
        out.append("  %s = %s," % (k, q(T[k][lang])))
    out.append("}\n")
out.append('''strings.esMX = setmetatable({}, { __index = strings.esES })

ns.strings = strings

ns.LANGUAGES = {
  { code = "enUS", name = "English" },
  { code = "deDE", name = "Deutsch" },
  { code = "ruRU", name = "Русский" },
  { code = "esES", name = "Español" },
  { code = "frFR", name = "Français" },
  { code = "ptBR", name = "Português (Brasil)" },
  { code = "koKR", name = "한국어" },
  { code = "zhCN", name = "简体中文" },
  { code = "zhTW", name = "繁體中文" },
}

local ALIASES = { enGB = "enUS", ptPT = "ptBR" }
local function Resolve(code)
  code = ALIASES[code] or code
  return strings[code] and code or "enUS"
end

function ns.GameLanguage() return Resolve(GetLocale and GetLocale() or "enUS") end
ns.lang = ns.GameLanguage()

-- code: "auto" (game language) or one of ns.LANGUAGES; texts built before keep their language
-- until /reload
function ns.SetLanguage(code)
  if code == "auto" or not code then ns.lang = ns.GameLanguage() else ns.lang = Resolve(code) end
end

function ns.LanguageName(code)
  for _, l in ipairs(ns.LANGUAGES) do if l.code == code then return l.name end end
  return code
end

ns.L = setmetatable({}, { __index = function(_, k)
  local t = strings[ns.lang]
  return (t and t[k]) or strings.enUS[k]
end })
''')
open(sys.argv[1], "w").write("\n".join(out))
print(len(KEYS), "keys")
