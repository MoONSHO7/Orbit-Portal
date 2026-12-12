local _, addon = ...

local STRINGS = {
    enUS = {
        "Reset Position",
        "Rescan",
        "Short Name",
        "Favorite Marker",
        "Cooldown Text",
        "Rotate",
        "Set Curve above 0 to rotate.",
    },
    deDE = {
        "Position zurücksetzen",
        "Erneut suchen",
        "Kurzname",
        "Favoritenmarkierung",
        "Abklingzeittext",
        "Drehung",
        "Stelle die Krümmung über 0, um die Leiste zu drehen.",
    },
    frFR = {
        "Réinitialiser la position",
        "Analyser à nouveau",
        "Nom court",
        "Marqueur de favori",
        "Texte de recharge",
        "Rotation",
        "Réglez la courbure au-dessus de 0 pour faire pivoter.",
    },
    esES = {
        "Restablecer posición",
        "Volver a buscar",
        "Nombre corto",
        "Marcador de favorito",
        "Texto de reutilización",
        "Rotación",
        "Pon la curvatura por encima de 0 para rotar.",
    },
    ptBR = {
        "Redefinir posição",
        "Verificar novamente",
        "Nome curto",
        "Marcador de favorito",
        "Texto de recarga",
        "Rotação",
        "Defina a curvatura acima de 0 para girar.",
    },
    ruRU = {
        "Сбросить позицию",
        "Повторить поиск",
        "Краткое название",
        "Метка избранного",
        "Текст восстановления",
        "Поворот",
        "Установите изгиб больше 0, чтобы поворачивать.",
    },
    koKR = {
        "위치 초기화",
        "다시 검색",
        "짧은 이름",
        "즐겨찾기 표시",
        "재사용 대기시간 글자",
        "회전",
        "회전하려면 곡선을 0보다 크게 설정하세요.",
    },
    zhCN = {
        "重置位置",
        "重新扫描",
        "简称",
        "收藏标记",
        "冷却文字",
        "旋转",
        "将弧形设为大于 0 才能旋转。",
    },
    zhTW = {
        "重置位置",
        "重新掃描",
        "簡稱",
        "收藏標記",
        "冷卻文字",
        "旋轉",
        "將弧形設為大於 0 才能旋轉。",
    },
}
local KEYS = {
    "PLU_PORTAL_RESET_POSITION",
    "PLU_PORTAL_RESCAN",
    "PLU_PORTAL_SHORT_LABEL",
    "PLU_PORTAL_FAVORITE_MARKER",
    "PLU_PORTAL_TIMER",
    "PLU_PORTAL_ROTATE",
    "PLU_PORTAL_ROTATE_NEEDS_CURVE",
}

local locale = GetLocale()
if locale == "esMX" then
    locale = "esES"
end
for index, key in ipairs(KEYS) do
    addon.L[key] = (STRINGS[locale] or STRINGS.enUS)[index]
end
