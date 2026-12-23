# Ibadah Minder

A Java Swing desktop application, with an Arabic interface, that brings daily worship tools together: prayer alarm, Azkar reminders, Quran, fasting, Zakat and Duaa.

## Features

| Section | What it does |
|---|---|
| **الصلاة** (Prayer) | Describes the time of each prayer, shows the next prayer, and offers an alarm that plays the Azan and asks whether you have prayed |
| **القرآن** (Quran) | Displays Ayat al-Kursi and selected surahs |
| **الأذكار** (Azkar) | Pops up a chosen zikr repeatedly, at an interval from 10 seconds to 1 hour |
| **الصيام** (Fasting) | Lists voluntary fasting days: Mondays and Thursdays, and the 13th to 15th of the month |
| **الزكاة** (Zakat) | Calculates 2.5% of the amount entered if it reaches the nisab (85 g of gold) |
| **الدعاء** (Duaa) | Scrollable collection of duaas |

## Built with

- **Java Swing and AWT** for the windows, layouts and custom-painted rounded buttons
- **`java.util.Timer`** for reminders and the prayer alarm
- **`java.time.LocalTime`** for finding the next prayer
- **`javax.sound.sampled`** for playing the Azan

No external libraries are needed.

## Run it

You need a JDK (8 or later).

```bash
git clone https://github.com/Menna-AbdElGawad/IbadaReminderApp.git
cd IbadaReminderApp
javac -encoding UTF-8 -d out "Src code.java"
java -cp out Main
```

The interface uses the Almarai font if it is installed, and a default font otherwise.

**Azan sound:** the audio file is not included. To hear it, change the path in `playAdan()` inside `Src code.java` to a `.wav` file on your computer. Without it, the prayer prompt still appears, but silently.

## Current limitations

- The fasting days are listed, but have no detail page yet.
- Prayer times are fixed in the code (`getPrayerTime()`) and do not change with the date or city.
- The alarm covers the next prayer of the current day, and must be enabled again for the one after it.
- The gold price used for the nisab is a fixed value (`goldPrice` in `calculateZakat()`). Set it to the current local price per gram before relying on the result.

## Author

**Menna AbdElGawad** · [Portfolio](https://menna-abdelgawad.github.io/my-portfolio/) · [LinkedIn](https://www.linkedin.com/in/menna-abdelgawad-bb19b0279)
