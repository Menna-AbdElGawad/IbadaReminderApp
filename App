import java.io.File;
import java.io.IOException;
import java.time.LocalTime;
import java.util.*;
import javax.sound.sampled.*;
import javax.swing.*;
import java.awt.*;
import java.awt.event.ActionEvent;
import java.awt.event.ActionListener;
import java.util.List;
import java.util.Timer;


class Main {
    public static class Buttons extends JFrame implements ActionListener {

        JButton b1, b2, b3, b4, b5, b6;

        public Buttons() {
            this.setTitle("Ibadah Minder");
            this.setSize(800, 700);
            this.setLayout(new GridLayout(3, 1, 5, 10));
            this.setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);

            Font customFont = new Font("Almarai", Font.BOLD, 20);

            b1 = createButton("الصلاة", customFont);
            b2 = createButton("القرآن", customFont);
            b3 = createButton("الأذكار", customFont);
            b4 = createButton("الصيام", customFont);
            b5 = createButton("الزكاة", customFont);
            b6 = createButton("الدعاء", customFont);

            this.add(b1);
            this.add(b2);
            this.add(b3);
            this.add(b4);
            this.add(b5);
            this.add(b6);

            this.setVisible(true);
        }

        private JButton createButton(String text, Font font) {
            JButton b = new JButton(text);
            b.setFont(font);
            b.setFocusable(false);
            b.setBackground(new Color(55, 90, 74, 255));
            b.setForeground(Color.WHITE);
            b.setBorder(BorderFactory.createEtchedBorder());
            b.addActionListener(this);
            return b;
        }

        @Override
        public void actionPerformed(ActionEvent e) {
            if (e.getSource() == b1) {
                new SecondWindow("مواقيت الصلاة", Arrays.asList("الفجر", "الظهر", "العصر", "المغرب", "العشاء"));
                SecondWindow.PrayerAlarm alarm = new SecondWindow.PrayerAlarm();
                alarm.startAlram();
            } else if (e.getSource() == b2) {
                new SecondWindow("القرآن", Arrays.asList("آية الكرسي", "الإخلاص", "الفلق", "الناس", "الملك"));
            } else if (e.getSource() == b3) {
                new SecondWindow.AzkarReminderWindow();
            } else if (e.getSource() == b4) {
                new SecondWindow("مواعيد الصيام", Arrays.asList("الإثنين والخميس", "13-14-15 من الشهر"));
            } else if (e.getSource() == b5) {
                SecondWindow.calculateZakat();
            } else if (e.getSource() == b6) {
                SecondWindow.Duaa();
            }

        }
    }

    public static class SecondWindow extends JFrame implements ActionListener {
        JFrame frame;
        JPanel panel;
        JButton[] buttons;
        List<String> items;
        Map<String, String> dataMap;
        static Timer azkarTimer;

        public SecondWindow(String title, List<String> items) {
            frame = new JFrame(title);
            frame.setSize(800, 700);
            frame.setDefaultCloseOperation(JFrame.DISPOSE_ON_CLOSE);

            panel = new JPanel();
            panel.setLayout(new GridLayout(items.size(), 1, 5, 10));
            panel.setBackground(new Color(239, 242, 248, 255));

            Font customFont = new Font("Almarai", Font.BOLD, 20);
            buttons = new JButton[items.size()];
            dataMap = new HashMap<>();

            dataMap.put("الفجر", "وقت الفجر يبدأ من طلوع الفجر حتى قبل شروق الشمس.");
            dataMap.put("الظهر", "وقت الظهر يبدأ بعد زوال الشمس عن وسط السماء حتى قبل العصر.");
            dataMap.put("العصر", "وقت العصر يبدأ عند اصفرار الشمس حتى غروبها.");
            dataMap.put("المغرب", "وقت المغرب يبدأ من غروب الشمس حتى بداية العشاء.");
            dataMap.put("العشاء", "وقت العشاء يبدأ بعد انتهاء وقت المغرب حتى منتصف الليل.");

            dataMap.put("آية الكرسي", "﴿ اللَّهُ لَا إِلَهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ" +
                    " لَهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ مَنْ ذَا الَّذِي يَشْفَعُ عِنْدَهُ إِلَّا بِإِذْنِه" +
                    "ِ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ وَلَا يُحِيطُونَ بِشَيْءٍ مِنْ عِلْمِهِ إِلَّا بِمَا شَاء" +
                    "َ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ وَلاَ يَؤُودُهُ حِفْظُهُمَا وَهُوَ الْعَلِيُّ الْعَظِيمُ ﴾\n" +
                    "[ البقرة: 255]");

            dataMap.put("الفاتحة", "بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ (1)\n" +
                    "﴿ ٱلۡحَمۡدُ لِلَّهِ رَبِّ ٱلۡعَٰلَمِينَ (2)\n" +
                    "ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ (3)" +
                    " مَٰلِكِ يَوۡمِ ٱلدِّينِ (4)\n" +
                    "إِيَّاكَ نَعۡبُدُ وَإِيَّاكَ نَسۡتَعِينُ (5)" +
                    " ٱهۡدِنَا\n" +
                    "ٱلصِّرَٰطَ ٱلۡمُسۡتَقِيمَ (6)" +
                    " صِرَٰطَ ٱلَّذِينَ أَنۡعَمۡتَ\n" +
                    "عَلَيۡهِمۡ غَيۡرِ ٱلۡمَغۡضُوبِ عَلَيۡهِمۡ\n" +
                    "وَلَا ٱلضَّآلِّينَ (7) ﴾"
            );

            dataMap.put("الإخلاص", "بسم الله الرحمن الرحيم\n" +
                    "﴿ قُلۡ هُوَ ٱللَّهُ أَحَدٌ (1)" +
                    " ٱللَّهُ ٱلصَّمَدُ (2)" +
                    " لَمۡ يَلِدۡ وَلَمۡ يُولَدۡ (3)" +
                    " وَلَمۡ يَكُن لَّهُۥ كُفُوًا أَحَدُۢ (4) ﴾");

            dataMap.put("الناس", "بسم الله الرحمن الرحيم\n" +
                    "﴿ قُلۡ أَعُوذُ بِرَبِّ ٱلنَّاسِ (1)" +
                    " مَلِكِ ٱلنَّاسِ (2)" +
                    " إِلَٰهِ ٱلنَّاسِ (3)" +
                    " مِن شَرِّ ٱلۡوَسۡوَاسِ ٱلۡخَنَّاسِ (4)" +
                    " ٱلَّذِي يُوَسۡوِسُ فِي صُدُورِ ٱلنَّاسِ (5)" +
                    " مِنَ ٱلۡجِنَّةِ وَٱلنَّاسِ (6) ﴾");

            dataMap.put("الفلق", "بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ\n" +
                    "﴿ قُلۡ أَعُوذُ بِرَبِّ ٱلۡفَلَقِ (1)\n" +
                    "مِن شَرِّ مَا خَلَقَ (2)\n" +
                    "وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ (3)\n" +
                    "وَمِن شَرِّ ٱلنَّفَّٰثَٰتِ فِي ٱلۡعُقَدِ (4)\n" +
                    "وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ (5) ﴾"
            );

            dataMap.put("الملك" , "بسم الله الرحمن الرحيم\n" +
                    "﴿ تَبَٰرَكَ ٱلَّذِي بِيَدِهِ ٱلۡمُلۡكُ وَهُوَ عَلَىٰ كُلِّ شَيۡءٖ قَدِيرٌ (1) ٱلَّذِي خَلَقَ ٱلۡمَوۡتَ وَٱلۡحَيَوٰةَ لِيَبۡلُوَكُمۡ أَيُّكُمۡ أَحۡسَنُ عَمَلٗاۚ وَهُوَ ٱلۡعَزِيزُ ٱلۡغَفُورُ (2)" +
                            " ٱلَّذِي خَلَقَ سَبۡعَ سَمَٰوَٰتٖ طِبَاقٗاۖ مَّا تَرَىٰ فِي خَلۡقِ ٱلرَّحۡمَٰنِ مِن تَفَٰوُتٖۖ فَٱرۡجِعِ ٱلۡبَصَرَ هَلۡ تَرَىٰ مِن فُطُورٖ (3) ثُمَّ ٱرۡجِعِ ٱلۡبَصَرَ كَرَّتَيۡنِ يَنقَلِبۡ إِلَيۡكَ ٱلۡبَصَرُ خَاسِئٗا وَهُوَ حَسِيرٞ (4)" +
                            " وَلَقَدۡ زَيَّنَّا ٱلسَّمَآءَ ٱلدُّنۡيَا بِمَصَٰبِيحَ وَجَعَلۡنَٰهَا رُجُومٗا لِّلشَّيَٰطِينِۖ وَأَعۡتَدۡنَا لَهُمۡ عَذَابَ ٱلسَّعِيرِ (5) وَلِلَّذِينَ كَفَرُواْ بِرَبِّهِمۡ عَذَابُ جَهَنَّمَۖ وَبِئۡسَ ٱلۡمَصِيرُ (6)" +
                            " إِذَآ أُلۡقُواْ فِيهَا سَمِعُواْ لَهَا شَهِيقٗا وَهِيَ تَفُورُ (7) تَكَادُ تَمَيَّزُ مِنَ ٱلۡغَيۡظِۖ كُلَّمَآ أُلۡقِيَ فِيهَا فَوۡجٞ سَأَلَهُمۡ خَزَنَتُهَآ أَلَمۡ يَأۡتِكُمۡ نَذِيرٞ (8)" +
                            " قَالُواْ بَلَىٰ قَدۡ جَآءَنَا نَذِيرٞ فَكَذَّبۡنَا وَقُلۡنَا مَا نَزَّلَ ٱللَّهُ مِن شَيۡءٍ إِنۡ أَنتُمۡ إِلَّا فِي ضَلَٰلٖ كَبِيرٖ (9) وَقَالُواْ لَوۡ كُنَّا نَسۡمَعُ أَوۡ نَعۡقِلُ مَا كُنَّا فِيٓ أَصۡحَٰبِ ٱلسَّعِيرِ (10)" +
                            " فَٱعۡتَرَفُواْ بِذَنۢبِهِمۡ فَسُحۡقٗا لِّأَصۡحَٰبِ ٱلسَّعِيرِ (11) إِنَّ ٱلَّذِينَ يَخۡشَوۡنَ رَبَّهُم بِٱلۡغَيۡبِ لَهُم مَّغۡفِرَةٞ وَأَجۡرٞ كَبِيرٞ (12)" +
                            " وَأَسِرُّواْ قَوۡلَكُمۡ أَوِ ٱجۡهَرُواْ بِهِۦٓۖ إِنَّهُۥ عَلِيمُۢ بِذَاتِ ٱلصُّدُورِ (13) أَلَا يَعۡلَمُ مَنۡ خَلَقَ وَهُوَ ٱللَّطِيفُ ٱلۡخَبِيرُ (14)" +
                            " هُوَ ٱلَّذِي جَعَلَ لَكُمُ ٱلۡأَرۡضَ ذَلُولٗا فَٱمۡشُواْ فِي مَنَاكِبِهَا وَكُلُواْ مِن رِّزۡقِهِۦۖ وَإِلَيۡهِ ٱلنُّشُورُ (15) ءَأَمِنتُم مَّن فِي ٱلسَّمَآءِ أَن يَخۡسِفَ بِكُمُ ٱلۡأَرۡضَ فَإِذَا هِيَ تَمُورُ (16)" +
                            " أَمۡ أَمِنتُم مَّن فِي ٱلسَّمَآءِ أَن يُرۡسِلَ عَلَيۡكُمۡ حَاصِبٗاۖ فَسَتَعۡلَمُونَ كَيۡفَ نَذِيرِ (17) وَلَقَدۡ كَذَّبَ ٱلَّذِينَ مِن قَبۡلِهِمۡ فَكَيۡفَ كَانَ نَكِيرِ (18)" +
                            " أَوَلَمۡ يَرَوۡاْ إِلَى ٱلطَّيۡرِ فَوۡقَهُمۡ صَٰٓفَّٰتٖ وَيَقۡبِضۡنَۚ مَا يُمۡسِكُهُنَّ إِلَّا ٱلرَّحۡمَٰنُۚ إِنَّهُۥ بِكُلِّ شَيۡءِۭ بَصِيرٌ (19) أَمَّنۡ هَٰذَا ٱلَّذِي هُوَ جُندٞ لَّكُمۡ يَنصُرُكُم مِّن دُونِ ٱلرَّحۡمَٰنِۚ إِنِ ٱلۡكَٰفِرُونَ إِلَّا فِي غُرُورٍ (20)" +
                            " أَمَّنۡ هَٰذَا ٱلَّذِي يَرۡزُقُكُمۡ إِنۡ أَمۡسَكَ رِزۡقَهُۥۚ بَل لَّجُّواْ فِي عُتُوّٖ وَنُفُورٍ (21) أَفَمَن يَمۡشِي مُكِبًّا عَلَىٰ وَجۡهِهِۦٓ أَهۡدَىٰٓ أَمَّن يَمۡشِي سَوِيًّا عَلَىٰ صِرَٰطٖ مُّسۡتَقِيمٖ (22)" +
                            " قُلۡ هُوَ ٱلَّذِيٓ أَنشَأَكُمۡ وَجَعَلَ لَكُمُ ٱلسَّمۡعَ وَٱلۡأَبۡصَٰرَ وَٱلۡأَفۡـِٔدَةَۚ قَلِيلٗا مَّا تَشۡكُرُونَ (23) قُلۡ هُوَ ٱلَّذِي ذَرَأَكُمۡ فِي ٱلۡأَرۡضِ وَإِلَيۡهِ تُحۡشَرُونَ (24)" +
                            " وَيَقُولُونَ مَتَىٰ هَٰذَا ٱلۡوَعۡدُ إِن كُنتُمۡ صَٰدِقِينَ (25) قُلۡ إِنَّمَا ٱلۡعِلۡمُ عِندَ ٱللَّهِ وَإِنَّمَآ أَنَا۠ نَذِيرٞ مُّبِينٞ (26)" +
                            " فَلَمَّا رَأَوۡهُ زُلۡفَةٗ سِيٓـَٔتۡ وُجُوهُ ٱلَّذِينَ كَفَرُواْ وَقِيلَ هَٰذَا ٱلَّذِي كُنتُم بِهِۦ تَدَّعُونَ (27) قُلۡ أَرَءَيۡتُمۡ إِنۡ أَهۡلَكَنِيَ ٱللَّهُ وَمَن مَّعِيَ أَوۡ رَحِمَنَا فَمَن يُجِيرُ ٱلۡكَٰفِرِينَ مِنۡ عَذَابٍ أَلِيمٖ (28)" +
                            " قُلۡ هُوَ ٱلرَّحۡمَٰنُ ءَامَنَّا بِهِۦ وَعَلَيۡهِ تَوَكَّلۡنَاۖ فَسَتَعۡلَمُونَ مَنۡ هُوَ فِي ضَلَٰلٖ مُّبِينٖ (29) قُلۡ أَرَءَيۡتُمۡ إِنۡ أَصۡبَحَ مَآؤُكُمۡ غَوۡرٗا فَمَن يَأۡتِيكُم بِمَآءٖ مَّعِينِۭ (30) ﴾"
                    ) ;


            dataMap.put("زكاة المال", "النصاب: 85 جرام ذهب، الزكاة: 2.5% من المال بعد مرور سنة.");
            dataMap.put("زكاة الذهب", "إذا بلغ الذهب 85 جرامًا فأكثر، الزكاة: 2.5%.");


            dataMap.put("سبحان الله وبحمده", "يُستحب تكرار هذا الذكر 100 مرة يوميًا.");
            dataMap.put("الحمد لله", "قول الحمد لله يُزيد النعم.");
            dataMap.put("لا إله إلا الله", "أفضل الذكر قول لا إله إلا الله.");
            dataMap.put("الله أكبر", "يُستحب تكرار الله أكبر في الأذان والصلاة.");

            dataMap.put("فضل صيام الاثنين والخميس: " , "فإن الاثنين والخميس يومان تعرض فيهما أعمال العباد، وكان رسول الله صلى الله عليه وسلم يصومهما.\n" +
                    "\n" +
                    "روى الترمذي وابن ماجه من حديث أبي هريرة أن النبي صلى الله عليه وسلم قال: تعرض الأعمال يوم الاثنين والخميس، فأحب أن يعرض عملي وأنا صائم. ويكفيهما هاتان الخصلتان فضلا.");
            dataMap.put("فضل صيام الليالي القمرية: " , "من الصيام المندوب، أو صيام التّطوُّع صيام ثلاثة أيَّام من كلِّ شهر قمري، والأفضل أن تكون الأيَّام البيض - نسبة إلى لياليها البيض- وهي الثَّالث عشر، والرَّابع عشر، والخامس عشر، وسمِّيت بيضاً لابيضاض ليلها بالقمر، وأجرها كصوم الدهر أي كصوم كل أيام السنة، عند استمرار صيام هذه الأيام، فأجر صيام ثلاثة أيام يعدل صيام شهر بتضعيف الأجر، الحسنة بعشر أمثالها من غير حصول المضرَّة أو المفسدة التي في صيام الشهر كاملا. ودليلها ما رواه أبو ذر رضي الله عنه قال :أنَّ النَّبيَّ محمّدا صلّى الله عليه وسلم قال له: «إذا صمت من الشَّهر ثلاثة أيَّام، فصم ثالث عشرة، ورابع عشرة، وخامس عشرة» وفي أجرها روي عن النبي صلى الله عليه وسلم قال: صم من الشهر ثلاثة أيام، فإن الحسنة بعشر أمثالها، وذلك مثل صيام الدهر. وروي «أن النبي صلّى الله عليه وسلم كان يصوم عدة ثلاثة أيام من كل شهر».\n" +
                    "\n" +
                    "كما وردت أحاديث عن النبي تدل على فضل الأيام البيض منها:\n" +
                    "\n" +
                    "روي عن ابن عباس عن النبيﷺ: «كان لا يدع صوم أيام البيض، في سفر ولا حضر»\n" +
                    "روي عن النبي محمد: «إن كنتَ صائمًا فعَليك بالغُرِّ البيض: ثلاث عشرة، وأربع عشرةَ، وخمس عشرةَ».\n" +
                    "أوصى النبي الصحابة بصيام الأيام البيض، فقال واصفًا صيامها: «هي صيام الدهر».\n" +
                    "وعن عبد الله بن عمرو بن العاص قال:《قال لي رسول الله صلى الله عليه وسلم:وإن بحسبك أن تصوم كل شهر ثلاثة أيام؛ فإن لك بكل حسنة عشر أمثالها فإن ذلك صيام الدهر كله.》\n" +
                    "وعن أبي ذر قال:《قال لي رسول الله صلى الله عليه وسلم: إذا صمت شيئًا من الشهر فصم ثلاث عشرة وأربع عشرة وخمس عشرة》."
            );

            for (int i = 0; i < items.size(); i++) {
                buttons[i] = createButton(items.get(i), customFont);
                panel.add(buttons[i]);
            }

            frame.add(panel);
            frame.setVisible(true);
        }

        private JButton createButton(String text, Font font) {
            JButton b = new JButton(text) {
                @Override
                protected void paintComponent(Graphics g) {
                    Graphics2D g2 = (Graphics2D) g.create();
                    g2.setRenderingHint(RenderingHints.KEY_ANTIALIASING, RenderingHints.VALUE_ANTIALIAS_ON);

                    g2.setColor(new Color(0, 0, 0, 50));
                    g2.fillRoundRect(2, 4, getWidth() - 4, getHeight() - 4, 15, 15);

                    g2.setColor(new Color(143, 166, 154));
                    g2.fillRoundRect(0, 0, getWidth() - 2, getHeight() - 2, 15, 15);

                    super.paintComponent(g);
                    g2.dispose();
                }

                @Override
                protected void paintBorder(Graphics g) {
                }
            };

            b.setFont(font);
            b.setFocusable(false);
            b.setOpaque(false);
            b.setContentAreaFilled(false);
            b.setForeground(Color.WHITE);
            b.setBorder(BorderFactory.createEmptyBorder(10, 10, 10, 10));

            b.addActionListener(this);
            return b;
        }


        @Override
        public void actionPerformed(ActionEvent e) {
            for (JButton b : buttons) {
                if (e.getSource() == b) {
                    String title = b.getText();

                    if (dataMap.containsKey(title)) {
                        new ThirdWindow(title, dataMap.get(title));
                    } else if (title.equals("زكاة المال") || title.equals("زكاة الذهب")) {
                        calculateZakat();
                    } else {
                        JOptionPane.showMessageDialog(frame, "لا توجد معلومات متاحة.");
                    }
                }
            }
        }

        public static void calculateZakat() {
            try {
                String input = JOptionPane.showInputDialog("أدخل قيمة المال (بالعملة المحلية):");
                if (input == null || input.trim().isEmpty()) {
                    JOptionPane.showMessageDialog(null, "الرجاء إدخال رقم صحيح.", "خطأ", JOptionPane.ERROR_MESSAGE);
                    return;
                }

                double wealth = Double.parseDouble(input);
                double goldPrice = 70;
                double nisab = 85 * goldPrice;

                if (wealth >= nisab) {
                    double zakat = wealth * 0.025;
                    JOptionPane.showMessageDialog(null, "مقدار الزكاة الواجبة: " + zakat + " من العملة المحلية.");
                } else {
                    JOptionPane.showMessageDialog(null, "أنت غير مطالب بإخراج الزكاة لأن المال أقل من النصاب.");
                }
            } catch (NumberFormatException e) {
                JOptionPane.showMessageDialog(null, "الرجاء إدخال قيمة صحيحة.", "خطأ", JOptionPane.ERROR_MESSAGE);
            }
        }


        public static class AzkarReminderWindow extends JFrame implements ActionListener {
            private JComboBox<String> azkarList;
            private JComboBox<String> timeIntervals;
            private JButton startButton, stopButton, button1, button2;
            private static Timer azkarTimer;
            private static String selectedZikr = "";

            public AzkarReminderWindow() {
                this.setTitle("تذكير الأذكار");
                this.setSize(600, 550);
                this.setLayout(new GridLayout(2, 1));

                String[] azkarArray = {
                        "سبحان الله وبحمده",
                        "الحمد لله",
                        "لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير",
                        "الله أكبر",
                        "استغفر الله الذي لا إله إلا هو الحي القيوم وأتوب إليه",
                        "اللهم صل وسلم وبارك على سيدنا محمد",
                        "لا حول ولا قوة إلا بالله العلي العظيم",
                        "حسبي الله لا إله إلا هو عليه توكلت وهو رب العرش العظيم",
                        "بسم الله الذي لا يضر مع اسمه شيء في الأرض ولا في السماء وهو السميع العليم",
                        "أعوذ بكلمات الله التامات من شر ما خلق",
                        "بسم الله، توكلت على الله، ولا حول ولا قوة إلا بالله",
                        "سبحان الله العظيم وبحمده",
                        "اللهم إني أعوذ بك من الهم والحزن، والعجز والكسل، والبخل والجبن، وضلع الدين وغلبة الرجال",
                        "رضيت بالله ربًا، وبالإسلام دينًا، وبمحمد ﷺ نبيًا ورسولًا",
                        "اللهم أنت ربي، لا إله إلا أنت، خلقتني وأنا عبدك، وأنا على عهدك ووعدك ما استطعت، أعوذ بك من شر ما صنعت، أبوء لك بنعمتك علي وأبوء بذنبي فاغفر لي، فإنه لا يغفر الذنوب إلا أنت",
                        "اللهم بك أصبحنا وبك أمسينا وبك نحيا وبك نموت وإليك النشور",
                        "اللهم اجعل لي في قلبي نورًا، وفي لساني نورًا، وفي سمعي نورًا، وفي بصري نورًا، ومن فوقي نورًا، ومن تحتي نورًا، وعن يميني نورًا، وعن شمالي نورًا، ومن أمامي نورًا، ومن خلفي نورًا، واجعل لي نورًا",
                        "اللهم عافني في بدني، اللهم عافني في سمعي، اللهم عافني في بصري، لا إله إلا أنت",
                        "اللهم إني أعوذ بك من الكفر والفقر، وأعوذ بك من عذاب القبر، لا إله إلا أنت",
                        "اللهم إني أسألك العفو والعافية في الدنيا والآخرة",
                        "يا حي يا قيوم برحمتك أستغيث، أصلح لي شأني كله، ولا تكلني إلى نفسي طرفة عين",
                        "اللهم إني أسألك علما نافعًا، ورزقًا طيبًا، وعملاً متقبلًا",
                        "سبحان الله، والحمد لله، ولا إله إلا الله، والله أكبر",
                        "اللهم إني أسألك الهدى والتقى والعفاف والغنى",
                        "اللهم إني أعوذ بك من البرص والجنون والجذام ومن سيئ الأسقام",
                        "اللهم قني عذابك يوم تبعث عبادك",
                        "اللهم إني أسألك خير هذا اليوم وخير ما بعده، وأعوذ بك من شر هذا اليوم وشر ما بعده",
                        "أصبحنا وأصبح الملك لله، والحمد لله، لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير",
                        "اللهم إني أعوذ بك من فتنة القول والعمل، وأعوذ بك من الحور بعد الكور",
                        "اللهم إني أعوذ بك من الهم والحزن، وأعوذ بك من العجز والكسل، وأعوذ بك من الجبن والبخل، وأعوذ بك من غلبة الدين وقهر الرجال"
                };


                azkarList = new JComboBox<>(azkarArray);

                String[] times = {
                        "10 ثوانٍ",
                        "30 ثانية" ,
                        "1 دقيقة" ,
                        "5 دقائق",
                        "10 دقائق",
                        "30 دقيقة",
                        "ساعة"
                };

                timeIntervals = new JComboBox<>(times);

                startButton = new JButton("ابدأ التذكير");
                stopButton = new JButton("إيقاف التذكير");
                startButton.addActionListener(this);
                stopButton.addActionListener(this);

                this.add(azkarList);
                this.add(timeIntervals);
                this.add(startButton);
                this.add(stopButton);

                this.setVisible(true);
            }

            @Override
            public void actionPerformed(ActionEvent e) {
                if (e.getSource() == startButton) {
                    startAzkarReminder();
                } else if (e.getSource() == stopButton) {
                    stopAzkarReminder();
                }
            }

            private void startAzkarReminder() {
                if (azkarTimer != null) {
                    azkarTimer.cancel();
                }

                selectedZikr = (String) azkarList.getSelectedItem();
                int interval = getIntervalFromSelection((String) timeIntervals.getSelectedItem());

                azkarTimer = new Timer();
                azkarTimer.scheduleAtFixedRate(new TimerTask() {
                    @Override
                    public void run() {
                        JOptionPane.showMessageDialog(null, "تذكير: " + selectedZikr, "تذكير بالذكر", JOptionPane.INFORMATION_MESSAGE);
                    }
                }, interval, interval);
            }

            private void stopAzkarReminder() {
                if (azkarTimer != null) {
                    azkarTimer.cancel();
                    JOptionPane.showMessageDialog(null, "تم إيقاف التذكير.", "إيقاف التذكير", JOptionPane.INFORMATION_MESSAGE);
                }
            }

            private int getIntervalFromSelection(String selection) {
                switch (selection) {
                    case "10 ثوانٍ":
                        return 10 * 1000;
                    case "30 ثانية":
                        return 30 * 1000;
                    case "1 دقيقة" :
                        return 1 * 60 * 1000;
                    case "5 دقائق":
                        return 5 * 60 * 1000;
                    case "10 دقائق":
                        return 10 * 60 * 1000;
                    case "30 دقيقة":
                        return 30 * 60 * 1000;
                    case "ساعة":
                        return 60 * 60 * 1000;
                    default:
                        return 10 * 60 * 1000;
                }
            }
        }

        private static void Duaa() {
            JFrame frame = new JFrame("الدعاء");
            frame.setDefaultCloseOperation(JFrame.DISPOSE_ON_CLOSE);
            frame.setSize(600, 550);
            frame.setLayout(new BorderLayout());

            String[] doaaArray = {
                    "اللهم لك أسلمت، وبك آمنت، وعليك توكلت، وإليك خاصمت، وبك حاكمت، فاغفر لي ما قدمت وما أخرت، وأسررت وأعلنت، وما أنت أعلم به مني، لا إله إلا أنت.\nمتفق عليه.\n",
                    "اللهم ربنا لك الحمد، ملء السماوات وملء الأرض، وملء ما شئت من شيء بعد، أهل الثناء والمجد، لا مانع لما أعطيت، ولا معطي لما منعت، ولا ينفع ذا الجد منك الجد.\nأخرجه مسلم.\n",
                    "سبحانك اللهم ربنا وبحمدك، اللهم اغفر لي.\nمتفق عليه.\n",
                    "اللهم إني ظلمت نفسي ظلمًا كثيرًا، ولا يغفر الذنوب إلا أنت، فاغفر لي مغفرة من عندك، وارحمني، إنك أنت الغفور الرحيم.\nمتفق عليه.\n",
                    "اللهم إني أسألك العفو والعافية في الدنيا والآخرة، اللهم إني أسألك العفو والعافية في ديني ودنياي وأهلي ومالي.\nأخرجه الترمذي.\n",
                    "اللهم مصرف القلوب صرف قلوبنا على طاعتك.\nرواه مسلم.\n",
                    "اللهم إني أعوذ بك من زوال نعمتك، وتحول عافيتك، وفجاءة نقمتك، وجميع سخطك.\nرواه مسلم.\n",
                    "اللهم إني أعوذ بك من الهم والحزن، والعجز والكسل، والبخل والجبن، وضلع الدين وغلبة الرجال.\nمتفق عليه.\n",
                    "اللهم أصلح لي ديني الذي هو عصمة أمري، وأصلح لي دنياي التي فيها معاشي، وأصلح لي آخرتي التي فيها معادي، واجعل الحياة زيادة لي في كل خير، واجعل الموت راحة لي من كل شر.\nرواه مسلم.\n",
                    "اللهم اجعل لي نورًا في قلبي، ونورًا في لساني، ونورًا في سمعي، ونورًا في بصري، ونورًا من فوقي، ونورًا من تحتي، ونورًا عن يميني، ونورًا عن شمالي، ونورًا من أمامي، ونورًا من خلفي، واجعل لي نورًا.\nرواه البخاري ومسلم.\n",
                    "اللهم إني أسألك الجنة وما قرب إليها من قول وعمل، وأعوذ بك من النار وما قرب إليها من قول وعمل.\nرواه أحمد.\n",
                    "اللهم اجعل آخر كلامنا من الدنيا لا إله إلا الله محمد رسول الله، وتوفنا وأنت راضٍ عنا غير غضبان.\n",
                    "اللهم إني أعوذ بك من فتنة القول والعمل، وأعوذ بك من الحور بعد الكور.\nرواه مسلم.\n",
                    "اللهم إنك عفو تحب العفو فاعف عني.\nرواه الترمذي.\n",
                    "اللهم إني أعوذ بك من الشك والشرك، وأعوذ بك من الحسد والحقد، وأعوذ بك من سوء الخلق.\n",
                    "اللهم اجعلنا من التوابين، واجعلنا من المتطهرين، واجعلنا من عبادك الصالحين.\n",
                    "اللهم اغفر لي، وارحمني، واهدني، وعافني، وارزقني.\nرواه مسلم.\n",
                    "اللهم إني أسألك علما نافعًا، ورزقًا طيبًا، وعملاً متقبلًا.\nرواه ابن ماجه.\n",
                    "اللهم إني أسألك حسن الخاتمة، اللهم اجعل آخر أعمالنا من الصالحات، وخاتمة أعمالنا خيرًا مما سبق.\n",
                    "اللهم ارزقني حبك، وحب من يحبك، وحب كل عمل يقربني إلى حبك.\nرواه أحمد.\n",
                    "اللهم إني أسألك أن تجعل القرآن العظيم ربيع قلبي، ونور صدري، وجلاء حزني، وذهاب همي.\nرواه أحمد.\n",
                    "اللهم أعني على ذكرك وشكرك وحسن عبادتك.\nرواه أبو داود.\n",
                    "اللهم لا تدع لنا ذنبًا إلا غفرته، ولا همًا إلا فرجته، ولا دَينًا إلا قضيته، ولا حاجةً من حوائج الدنيا والآخرة إلا قضيتها برحمتك يا أرحم الراحمين.\n",
                    "اللهم إني أسألك من الخير كله، عاجله وآجله، ما علمتُ منه وما لم أعلم، وأعوذ بك من الشر كله، عاجله وآجله، ما علمتُ منه وما لم أعلم.\n",
                    "اللهم إني أسألك الهدى والتقى والعفاف والغنى.\nرواه مسلم.\n",
                    "اللهم اجعل لي من أمري فرجًا ومخرجًا، وارزقني من حيث لا أحتسب.\n",
                    "اللهم يا مقلب القلوب ثبت قلبي على دينك.\nرواه الترمذي.\n",
                    "اللهم إني أسألك رزقًا واسعًا، وعملاً متقبلاً، وشفاءً من كل داء، وراحةً للقلب والنفس.\n",
                    "اللهم اجعلنا من الذاكرين لك، الشاكرين لنعمك، الصابرين على بلائك، الفائزين بجنتك.\n",
                    "اللهم اغفر لي خطيئتي، وجهلي، وإسرافي في أمري، وما أنت أعلم به مني، اللهم اغفر لي جِدّي وهزلي، وخطئي وعمدي، وكل ذلك عندي.\nرواه مسلم.\n",
                    "اللهم ارزقنا التوفيق والسداد، وأعنا على ما تحب وترضى، وبارك لنا في أعمالنا وأعمارنا.\n"
            };


            StringBuilder text = new StringBuilder();
            for (String doaa : doaaArray) {
                text.append(doaa).append("\n\n");
            }

            JTextArea textArea = new JTextArea(text.toString());
            textArea.setFont(new Font("Arial", Font.BOLD, 16));
            textArea.setEditable(false);
            textArea.setLineWrap(true);
            textArea.setWrapStyleWord(true);

            textArea.setComponentOrientation(ComponentOrientation.RIGHT_TO_LEFT);
            JScrollPane scrollPane = new JScrollPane(textArea);
            frame.add(scrollPane, BorderLayout.CENTER);

            frame.setVisible(true);
        }

        public static class PrayerAlarm {
            JFrame frame;
            JLabel label;
            JButton enableAlarm, disableAlarm;
            Timer timer;
            boolean alarmEnable = false;

            Map<String, LocalTime> prayerTimer;
            Clip clip;

            public PrayerAlarm() {
                frame = new JFrame("منبه الصلاة");
                frame.setSize(450, 450);
                frame.setLocationRelativeTo(null);

                label = new JLabel("الصلاة القادمة: ...");
                enableAlarm = new JButton("تفعيل المنبه");
                disableAlarm = new JButton("وقف المنبه");

                prayerTimer = getPrayerTime();
                timer = new Timer();

                enableAlarm.addActionListener(e -> startAlram());
                disableAlarm.addActionListener(e-> stopAlram());

                JPanel panel = new JPanel();
                panel.setLayout(new GridLayout(3, 1));
                panel.add(label);
                panel.add(enableAlarm);
                panel.add(disableAlarm);

                frame.add(panel);
                frame.setVisible(true);

                updateNextPrayer();
            }

            private Map<String, LocalTime> getPrayerTime() {
                Map<String, LocalTime> prayerTimer = new LinkedHashMap<>();
                prayerTimer.put("الفجر", LocalTime.of(5, 30));
                prayerTimer.put("الظهر", LocalTime.of(12, 0));
                prayerTimer.put("العصر", LocalTime.of(15, 45));
                prayerTimer.put("المغرب", LocalTime.of(17, 45));
                prayerTimer.put("العشاء", LocalTime.of(19, 45));
                return prayerTimer;
            }

            private void updateNextPrayer() {
                LocalTime now = LocalTime.now();
                for(Map.Entry<String, LocalTime> entry : prayerTimer.entrySet()) {
                    if(entry.getValue().isAfter(now)) {
                        label.setText("الصلاة القادمة : " + entry.getKey() + "في تمام الساعة " + entry.getValue());
                        return;
                    }
                }
                label.setText("الصلاة القادمة : الفجر غدا في تمام الساعة " + prayerTimer.get("الفجر"));

            }

            private void startAlram() {
                if (alarmEnable) return;
                alarmEnable = true;
                scheduleNext();
            }

            private void stopAlram() {
                alarmEnable = false;
                timer.cancel();
                timer = new Timer();
                if(clip != null && clip.isRunning()) {
                    clip.stop();
                }
            }

            private void scheduleNext() {
                LocalTime now = LocalTime.now();
                for(Map.Entry<String, LocalTime> entry : prayerTimer.entrySet()) {
                    if(entry.getValue().isAfter(now)) {
                        long delay = (entry.getValue().toSecondOfDay() - now.toSecondOfDay()) * 1000L;
                        timer.schedule(new TimerTask() {
                            public void run() {
                                playAdan();
                                int response = JOptionPane.showConfirmDialog(null, "هل اديت صلاتك؟" , "تأكيد أصلاة", JOptionPane.YES_NO_OPTION);
                                if (response == JOptionPane.YES_OPTION) {
                                    stopAlram();
                                }
                            }
                        }, delay);
                    break;
                    }
            }
        }

        private void playAdan() {
            try {
                File soundFile = new File("Adhan.mp3");
                AudioInputStream audioInputStream = AudioSystem.getAudioInputStream(soundFile);
                clip = AudioSystem.getClip();
                clip.open(audioInputStream);
                clip.start();
            } catch (UnsupportedAudioFileException | LineUnavailableException | IOException e) {
                e.printStackTrace();
            }
        }
        }

    }

    public static class ThirdWindow extends JFrame {
        public ThirdWindow(String title, String message) {
            this.setTitle(title);
            this.setSize(800, 700);
            this.setLayout(new BorderLayout());
            this.setDefaultCloseOperation(JFrame.DISPOSE_ON_CLOSE);

            JLabel label = new JLabel("<html><div style='text-align: center;'>" + message + "</div></html>", SwingConstants.CENTER);
            label.setFont(new Font("Almarai", Font.BOLD, 16));

            this.add(label, BorderLayout.CENTER);
            this.setVisible(true);
        }
    }

    public static void main(String[] args) {
        new Buttons();
    }
}
