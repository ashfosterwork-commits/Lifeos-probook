function ordinal(n) {
    if (n % 100 >= 11 && n % 100 <= 13) return n + "th"
    return n + (["th", "st", "nd", "rd"][n % 10] || "th")
}
function read(now) {
    const y = now.getFullYear(), m = now.getMonth(), d = now.getDate()
    const start = new Date(y, m, d), end = new Date(y, m, d + 1)
    const jan = new Date(y, 0, 1), next = new Date(y + 1, 0, 1)
    const days = "Sunday Monday Tuesday Wednesday Thursday Friday Saturday".split(" ")
    const months = "January February March April May June July August September October November December".split(" ")
    return {
        label: days[now.getDay()] + ", " + ordinal(d) + " " + months[m],
        day: (now - start) / (end - start),
        year: (now - jan) / (next - jan)
    }
}
function sky(code) {
    if (code >= 0 && code <= 3) return ["clear sky", "few clouds", "partly cloudy", "overcast"][code]
    if (code >= 95) return "thunderstorms"
    if (code >= 85) return "snow showers"
    if (code >= 80) return "showers"
    if (code >= 71) return "snow"
    if (code >= 61) return "rain"
    if (code >= 51) return "drizzle"
    if (code >= 45) return "fog"
    return ""
}
