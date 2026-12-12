-- Controversy check-in emails: a welcome email when someone signs up, then their scores and streaks every 3 days.
-- Run this once in Supabase > SQL Editor > New query. Safe to run more than once.
-- Emails go out through Resend. Your Resend key is kept in Supabase Vault (see the setup steps), never in this file.

create extension if not exists pg_net;
create extension if not exists pg_cron;

-- Who gets emails, and the private link that unsubscribes them.
create table if not exists public.email_prefs (
  user_id     uuid primary key references auth.users(id) on delete cascade,
  subscribed  boolean not null default true,
  token       uuid not null unique default gen_random_uuid(),
  welcomed_at timestamptz,
  last_sent   timestamptz,
  created_at  timestamptz not null default now()
);
alter table public.email_prefs enable row level security;   -- no policies: only the functions below touch it

-- Settings. 'start_at' is when this was switched on: accounts made before then are never emailed.
create table if not exists public.email_config (k text primary key, v text not null);
alter table public.email_config enable row level security;
insert into public.email_config values
  ('start_at', now()::text),
  ('from', 'Controversy <hello@controversy.fyi>'),
  ('site', 'https://controversy.fyi')
on conflict (k) do nothing;

-- A copy of the Argument of the Day questions, so the email can show today's one.
create table if not exists public.email_q (n int primary key, q text not null);
create table if not exists public.email_q_special (md text primary key, q text not null);
alter table public.email_q enable row level security;
alter table public.email_q_special enable row level security;
truncate public.email_q, public.email_q_special;
insert into public.email_q (n, q) values
(0,'Are there more wheels or doors in the world?'),
(1,'Should the man pay on the first date?'),
(2,'Is it ever okay to go through your partner’s phone?'),
(3,'Are Christmas decorations in November acceptable?'),
(4,'Your best friend’s partner is cheating. Do you tell them?'),
(5,'Is it wrong to tell kids Santa is real?'),
(6,'Can men and women really be just friends?'),
(7,'Does a straw have one hole or two?'),
(8,'Is ghosting ever okay?'),
(9,'Is a 10-year age gap a red flag?'),
(10,'Is it okay to ban kids from your wedding?'),
(11,'Should couples share their location 24/7?'),
(12,'Is liking someone’s thirst trap a kind of cheating?'),
(13,'Could 100 unarmed men beat one gorilla?'),
(14,'Could you land a plane if both pilots passed out?'),
(15,'Is reclining your seat on a plane rude?'),
(16,'Is emotional cheating worse than physical cheating?'),
(17,'Can you stay friends with your ex?'),
(18,'If your partner never posts you, are they hiding you?'),
(19,'Should people be cancelled for things they said 10 years ago?'),
(20,'Is cereal a soup?'),
(21,'Is water wet?'),
(22,'Would you date someone who earns way less than you?'),
(23,'Can a cheater ever change?'),
(24,'Should tipping be expected in the UK?'),
(25,'Should every couple sign a prenup?'),
(26,'Should billionaires exist?'),
(27,'Would you quit social media forever for £1 million?'),
(28,'Have aliens already visited Earth?'),
(29,'Joint bank account or keep your money separate?'),
(30,'Is eating meat morally wrong?'),
(31,'Should you live together before getting married?'),
(32,'Is a public proposal romantic or pressure?'),
(33,'Is AI art real art?'),
(34,'Should homework be banned?'),
(35,'Would you rather be rich or famous?'),
(36,'Should one parent stay at home with the kids?'),
(37,'Is dating your friend’s ex ever okay?'),
(38,'Should under-16s be banned from social media?'),
(39,'Is university still worth it?'),
(40,'Is it ever okay to cut off your parents?'),
(41,'Is leaving the group chat rude?'),
(42,'Is being an influencer a real job?'),
(43,'Should the four-day work week be normal?'),
(44,'Should zoos be banned?'),
(45,'Should 16-year-olds be allowed to vote?'),
(46,'You find £500 on the street. Do you keep it?'),
(47,'Is filming people at the gym for content okay?'),
(48,'Should tattoos affect getting a job?'),
(49,'Would you report a friend for cheating in an exam?'),
(50,'Should we be scared of AI?'),
(51,'Job hopping: smart or disloyal?'),
(52,'Should you ever lend money to friends?'),
(53,'Should couples split rent 50/50 if one earns way more?'),
(54,'Is breaking up over text ever okay?'),
(55,'Should parents read their teenager’s messages?'),
(56,'Should you be honest if your friend’s baby is ugly?'),
(57,'Would you rather be really tall or really short?'),
(58,'Should junk food adverts be banned?'),
(59,'Should you tell a friend their partner hit on you?'),
(60,'Should kids watch YouTube?'),
(61,'Should films be shorter?'),
(62,'Is it okay to date a coworker?'),
(63,'Should kids believe in the Tooth Fairy?'),
(64,'Should you work for free to get experience?'),
(65,'Is it okay to take the best bed on a group holiday?'),
(66,'Should you buy the cheapest or best version of things?'),
(67,'Should you be friends with your boss?'),
(68,'Should you spend money on experiences or things?'),
(69,'Should parents be able to see everything their kids do online?'),
(70,'Should you forgive a friend who forgot your birthday?'),
(71,'Would you rather your partner be your best friend or your soulmate?'),
(72,'Would you take a pill that made you never feel sad again?'),
(73,'Is it okay to film strangers for TikTok?'),
(74,'Should couples share dessert?'),
(75,'Is it rude to wear headphones in an office?'),
(76,'Would you rather have breakfast for every meal or dinner for every meal?'),
(77,'Should parents tell kids their exact salary?'),
(78,'Should siblings have to share friends?'),
(79,'Is it okay to keep a lost dog you find?'),
(80,'Should you plan a holiday or go with the flow?'),
(81,'Should you take your shoes off when you get home?'),
(82,'Should you introduce a new partner to your family quickly?'),
(83,'Should you ever eat food that’s past its best-before date?'),
(84,'Is it okay to quit a job without notice?'),
(85,'Should families eat dinner together every night?'),
(86,'Is a burrito a sandwich?'),
(87,'Would you rather live in a big city or a small village?'),
(88,'Should we have AI judges in courts?'),
(89,'Should you use cash or card?'),
(90,'Should couples have pet names for each other?'),
(91,'Should you lend money to family?'),
(92,'Should gyms have women-only hours?'),
(93,'Is it okay to ask for money for your birthday?'),
(94,'Should students get paid for good grades?'),
(95,'Should you snitch on someone cheating in an exam?'),
(96,'Is it worth having a skincare routine?'),
(97,'Should you share your meal on a date?'),
(98,'Should sugar be taxed even more?'),
(99,'Should cars be banned from city centres?'),
(100,'Is it acceptable to have dessert for breakfast?'),
(101,'Will we live on Mars in our lifetime?'),
(102,'Is Halloween better than Bonfire Night?'),
(103,'Should esports be in the Olympics?'),
(104,'Would you report your own sibling to the police?'),
(105,'Should you stay friends with someone who’s mean to waiters?'),
(106,'Should you always tell the truth to children?'),
(107,'Should you go to a friend’s gig even if their music is bad?'),
(108,'Should you tell coworkers your salary?'),
(109,'Should coffee be served in a mug or a cup?'),
(110,'Would you rather be the funniest person or the smartest person?'),
(111,'Would you rather have unlimited pizza or unlimited chocolate?'),
(112,'Should you tell your friend if their outfit looks bad?'),
(113,'Should cosmetic surgery be banned for under-25s?'),
(114,'Should you get engaged after six months?'),
(115,'Should you tell your friend they’re getting drunk too often?'),
(116,'Is it okay to unfollow someone you don’t know?'),
(117,'Would you rather always be cold or always be hot?'),
(118,'Would you rather be a famous singer or a famous athlete?'),
(119,'Is it okay to stop being friends with someone without explaining?'),
(120,'Should kids have bedtimes in the summer holidays?'),
(121,'Is it rude to leave a party without saying goodbye?'),
(122,'Should the legal drinking age be 21?'),
(123,'Are reality TV shows bad for society?'),
(124,'Should there be a “no emails after 6pm” rule?'),
(125,'Are memes a form of art?'),
(126,'Should you call out a friend’s racist joke?'),
(127,'Should you forgive someone who never apologises?'),
(128,'Would you rather have one great friend or many good friends?'),
(129,'Should you move cities for a partner?'),
(130,'Should you have to show ID to make a social media account?'),
(131,'Should friends do a joint holiday fund?'),
(132,'Is it wrong to have kids if you can’t afford them?'),
(133,'Is it romantic to write love letters?'),
(134,'Would you tell your best friend you’ve always had feelings for them?'),
(135,'Should older siblings have to babysit?'),
(136,'Should you say hi to your teacher outside school?'),
(137,'Is a coffee machine at home worth it?'),
(138,'Is a hot dog better with ketchup or mustard?'),
(139,'Should you tell someone they have bad breath?'),
(140,'Is it okay to have a favourite child?'),
(141,'Is a roast dinner better at home or in a pub?'),
(142,'Should you cut off a toxic family member?'),
(143,'Would you live forever if you could?'),
(144,'Is cereal better with hot milk?'),
(145,'Is it okay to compare your partner to an ex?'),
(146,'Is it okay to date your friend’s crush?'),
(147,'Is it rude to eat at your desk?'),
(148,'Should we stop flying to save the planet?'),
(149,'Is it okay to call your parents by their first names?'),
(150,'Is it rude to eat smelly food on public transport?'),
(151,'Is a tomato a fruit or a vegetable?'),
(152,'Would you rather marry for love or for money?'),
(153,'Is a Greggs sausage roll better than a homemade one?'),
(154,'Is a long-distance relationship worth trying?'),
(155,'Is a Pop-Tart a pastry or a sandwich?'),
(156,'Is it okay to move back home after uni?'),
(157,'Would you rather have no internet or no heating?'),
(158,'Should you negotiate your first salary?'),
(159,'Is it acceptable to wear pyjamas to the shops?'),
(160,'Would you rather have a partner who’s too clingy or too independent?'),
(161,'Should you share your Spotify Wrapped?'),
(162,'Should restaurants ban kids after 8pm?'),
(163,'Should you have your parents as a reference?'),
(164,'Is a bath better than a shower?'),
(165,'Would you rather go on a cruise or a road trip?'),
(166,'Should we bring back the ban on Sunday trading?'),
(167,'Would you go back in time to change one thing?'),
(168,'Should you go on holiday with your parents as an adult?'),
(169,'Should toilet roll hang over or under?'),
(170,'Should you name your car?'),
(171,'Should you ditch your diet on holiday?'),
(172,'Should you report a manager who’s rude?'),
(173,'Is it better to have a big bed or a big TV?'),
(174,'Should you take a job at a company you think is unethical?'),
(175,'Should you lie about your age on a dating app?'),
(176,'Should parents check their kids’ phones?'),
(177,'Is it better to shower in the morning or at night?'),
(178,'Is it better to be the oldest or youngest sibling?'),
(179,'Is it better to walk or get the bus?'),
(180,'Is it okay to steal food if you’re starving?'),
(181,'Should students be paid to go to school?'),
(182,'Should every town have free WiFi?'),
(183,'Should couples have the same group of friends?'),
(184,'Should social media apps have a time limit?'),
(185,'Is it acceptable to email your lecturer at midnight?'),
(186,'Should speed limits be 20mph in all towns?'),
(187,'Is it okay to keep secrets from your parents?'),
(188,'Is buying lottery tickets a waste of money?'),
(189,'Should you tell your parents about your relationship problems?'),
(190,'Should you be friends with coworkers outside work?'),
(191,'Should you always reply to group chat messages?'),
(192,'Should you ask for a pay rise every year?'),
(193,'Is it better to work for a big company or a small one?'),
(194,'Should work Christmas parties be compulsory?'),
(195,'Is it worth getting a credit card?'),
(196,'Should you lend your friend your student loan money?'),
(197,'Should you tip a hairdresser?'),
(198,'Should you say “Happy Christmas” or “Merry Christmas”?'),
(199,'Should you make friends with your neighbours?'),
(200,'Is it worth paying for a gym membership?'),
(201,'Is it okay to unfollow a friend on social media?'),
(202,'Should you get involved when a friend’s partner treats them badly?'),
(203,'Would you rather live without music or without TV?'),
(204,'Is Christmas dinner the best meal of the year?'),
(205,'Is it okay to pretend you’re busy to avoid someone?'),
(206,'Is it worth paying more for branded food?'),
(207,'Should the UK bring back national service?'),
(208,'Should you tell your partner you find someone else attractive?'),
(209,'Should parents tell kids they’re adopted?'),
(210,'Is breakfast the most important meal of the day?'),
(211,'Would you rather eat only sweet or only savoury food forever?'),
(212,'Should celebrities have to show when photos are edited?'),
(213,'Should every child learn to code?'),
(214,'Is it acceptable to ask friends to take their shoes off at your house?'),
(215,'Should you put milk or cereal in the bowl first?'),
(216,'Should you tell your partner you’ve cheated if they’ll never find out?'),
(217,'Should people be able to sell their own data?'),
(218,'Should influencers have to declare earnings?'),
(219,'Should you clap when the plane lands?'),
(220,'Should tips go to kitchen staff too?'),
(221,'Should you choose a uni for the city or the course?'),
(222,'Should adult kids pay rent to live at home?'),
(223,'Is binge-watching better than weekly episodes?'),
(224,'Would you rather be rich and lonely or poor and loved?'),
(225,'Would you rather have a long weekend every week or six weeks of holiday?'),
(226,'Should you go to a wedding you weren’t invited to the hen or stag of?'),
(227,'Is it okay to work two jobs secretly?'),
(228,'Should you buy second-hand or new?'),
(229,'Should couples split chores exactly 50/50?'),
(230,'Should you take turns hosting friends?'),
(231,'Is it okay to forget a friend’s birthday?'),
(232,'Should you be honest when a friend asks about their singing?'),
(233,'Is it okay for your partner to have a secret social media account?'),
(234,'Should we abolish GCSEs?'),
(235,'Should parents pay for their kids’ weddings?'),
(236,'Would you rather have a rewind button or a fast-forward button for life?'),
(237,'Should parents give kids a phone for safety?'),
(238,'Should you tell a stranger their tag is sticking out?'),
(239,'Is splitting the bill equally the fairest way?'),
(240,'Should kids get pocket money?'),
(241,'Is a hot dog a sandwich?'),
(242,'Should every student learn a musical instrument?'),
(243,'Is it okay to tell your partner your friend’s secret?'),
(244,'Should teenagers have a curfew?'),
(245,'Should you clean as you cook?'),
(246,'Is it okay for parents to read their kids’ diaries?'),
(247,'Should parents push their kids to go to uni?'),
(248,'Should you leave money to a pet in your will?'),
(249,'Should graduates take any job or wait for the right one?'),
(250,'Should friends tell each other their salaries?'),
(251,'Should families have a group chat?'),
(252,'Should companies be allowed to track employees working from home?'),
(253,'Is it okay to skip the queue for a friend?'),
(254,'Should students work during term time?'),
(255,'Is it okay to lie to your parents about where you’re going?'),
(256,'Should you tell your friend you can’t stand their new partner?'),
(257,'Is it okay to snoop on your partner’s social media likes?'),
(258,'Should the office have a nap room?'),
(259,'Should kids choose what’s for dinner sometimes?'),
(260,'Is it okay to have a best friend of the opposite sex in a relationship?'),
(261,'Should you stay together for the kids?'),
(262,'Should there be a dress code in offices?'),
(263,'Is it okay to ask for a gift receipt?'),
(264,'Should parents be banned from posting their kids online?'),
(265,'Should parents tell kids about money problems?'),
(266,'Should you pay for your friends when you earn more?'),
(267,'Should you tell your partner how many people you’ve slept with?'),
(268,'Should you dress up for a flight?'),
(269,'Is pizza better from a takeaway or a restaurant?'),
(270,'Is it okay to correct someone’s grammar?'),
(271,'Should we use the metric system for everything?'),
(272,'Should you be friends with your parents on social media?'),
(273,'Should there be a maximum wage?'),
(274,'Is it embarrassing to sing at karaoke?'),
(275,'Would you sacrifice one person to save five?'),
(276,'Should parents be friends with their kids?'),
(277,'Is it okay to cancel plans because you’re tired?'),
(278,'Is it rude to not offer guests a drink?'),
(279,'Should you go on a first date to the cinema?'),
(280,'Should influencers be regulated like TV adverts?'),
(281,'Should you stay with a partner your family hates?'),
(282,'Is it acceptable to wear shorts in winter?'),
(283,'Should pineapple go on pizza?'),
(284,'Should you haggle in shops?'),
(285,'Is it okay to have a favourite friend in your group?'),
(286,'Should you tell your friend their partner is boring?'),
(287,'Should every house have a smart speaker?'),
(288,'Should you tell your manager a coworker is lazy?'),
(289,'Should tickets be non-transferable to stop touts?'),
(290,'Would you rather lose your best friend or your partner?'),
(291,'Is it a “barm”, “bap”, “roll” or “batch”? Should there be one name for it?'),
(292,'Should you report a friend who’s driving after drinking?'),
(293,'Is breakfast in bed romantic?'),
(294,'Should you go to the gym on holiday?'),
(295,'Is it okay to date your friend’s sibling?'),
(296,'Should albums be released all at once or song by song?'),
(297,'Should socks be worn in bed?'),
(298,'Is it rude to always be late to meet friends?'),
(299,'Should you tell a friend their business idea is bad?'),
(300,'Would you rather have snow at Christmas or sun on your birthday?'),
(301,'Should you tip at a buffet?'),
(302,'Should cats be allowed outside?'),
(303,'Should uni attendance be compulsory?'),
(304,'Should you go on a holiday with your partner’s family?'),
(305,'Should parents tell kids if they were an accident?'),
(306,'Should couples go to bed at the same time?'),
(307,'Should music festivals ban phones?'),
(308,'Should you have a phone-free day each week?'),
(309,'Should parents let kids win at games?'),
(310,'Is cancel culture a good thing?'),
(311,'Should you share your location with your best friend?'),
(312,'Should driving tests be harder?'),
(313,'Is it okay to skip a lecture?'),
(314,'Is the internet making us smarter or dumber?'),
(315,'Should you buy a present for your friend’s partner?'),
(316,'Should you stay friends with someone who cheated on their partner?'),
(317,'Is it rude to ask how much someone paid for something?'),
(318,'Should you report a colleague stealing from work?'),
(319,'Should streaming services stop cancelling shows on cliffhangers?'),
(320,'Is it romantic to kiss in the rain?'),
(321,'Should we ban fast fashion?'),
(322,'Should teachers be allowed to have tattoos?'),
(323,'Should students get discounts everywhere?'),
(324,'Should employers check your social media before hiring?'),
(325,'Is a Jaffa Cake a cake or a biscuit?'),
(326,'Is it okay to use AI to write your essay?'),
(327,'Should kids choose their own clothes?'),
(328,'Would you clone your pet if you could?'),
(329,'Is Bigfoot real?'),
(330,'Should you dress smart for an online interview?'),
(331,'Should you put hobbies on your CV?'),
(332,'Is it okay to leave work exactly on time?'),
(333,'Would you rather never use your phone again or never watch TV again?'),
(334,'Should fast food come with health warnings?'),
(335,'Should we use robots for housework?'),
(336,'Should friends lend each other clothes?'),
(337,'Would you rather never have to sleep or never have to eat?'),
(338,'Would you rather have no eyebrows or no eyelashes?'),
(339,'Should you move your parents in when they get old?'),
(340,'Is it okay to use filters on photos?'),
(341,'Should we pay people to recycle?'),
(342,'Should you go to a friend’s wedding if you can’t afford it?'),
(343,'Is it cringe to post gym selfies?'),
(344,'Is camping fun?'),
(345,'Should phones be banned in schools?'),
(346,'Should we have more bank holidays?'),
(347,'Should you buy a house with a friend?'),
(348,'Is it okay to put ketchup on everything?'),
(349,'Is podcasting just talking?'),
(350,'Is it okay to tell white lies?'),
(351,'Should you tell your friends you’ve gone viral?'),
(352,'Is gravy better than ketchup on chips?'),
(353,'Is it okay to eat the last chip without asking?'),
(354,'Is it okay to always pick the restaurant?'),
(355,'Is it okay to read the last page of a book first?'),
(356,'Would you rather see the future or change the past?'),
(357,'Should you go swimming in the sea in the UK?'),
(358,'Is tea better than coffee?'),
(359,'Should everyone have to retake their driving test at 70?'),
(360,'Should people be able to vote online?'),
(361,'Should you post your partner on your birthday?'),
(362,'Should we have a four-day school week?'),
(363,'Would you rather wear a suit or pyjamas every day?'),
(364,'Should the rich pay much higher taxes?'),
(365,'Should you say “I love you” over text?'),
(366,'Would you rather know what everyone thinks of you or never know?'),
(367,'Is it okay to have a favourite parent?'),
(368,'Is it okay to eat food in the supermarket before paying?'),
(369,'Should you lend money to a partner?'),
(370,'Should kids call adult friends of their parents “aunty” or “uncle”?'),
(371,'Is BeReal better than Instagram?'),
(372,'Is it acceptable to dunk biscuits in tea?'),
(373,'Is it okay to date two people at once?'),
(374,'Should you tell someone they have something in their teeth?'),
(375,'Is it better to save or spend your birthday money?'),
(376,'Should you always finish your plate?'),
(377,'Should you avoid spoilers at all costs?'),
(378,'Is it better to be a morning person or a night owl?'),
(379,'Is it better to be early or late to a party?'),
(380,'Should we have a digital ID card?'),
(381,'Is it okay to skip family events for friends?'),
(382,'Is it rude to text at the cinema?'),
(383,'Is a partner who never wants to go out a dealbreaker?'),
(384,'Would you rather live in a treehouse or a houseboat?'),
(385,'Is it wrong to wear real fur?'),
(386,'Should you stop watching a creator who said something offensive years ago?'),
(387,'Is it okay to give your pet a human name?'),
(388,'Is it okay to use your work laptop for personal stuff?'),
(389,'Should you end a friendship over money?'),
(390,'Would you rather fight 1 horse-sized duck or 100 duck-sized horses?'),
(391,'Would you rather have a pet dragon or a pet unicorn?'),
(392,'Is it okay to cheat if you’re unhappy in the relationship?'),
(393,'Should you forgive a partner who reads your diary?'),
(394,'Should you have a budget?'),
(395,'Should parents give kids an inheritance or spend it all?'),
(396,'Would you rather have a boring job with great pay or a fun job with low pay?'),
(397,'Would you want to know if your partner cheated years ago?'),
(398,'Should celebrities share their political views?'),
(399,'Would you rather be able to fly or be invisible?'),
(400,'Should you meet your partner’s friends before their family?'),
(401,'Is it okay to read someone’s diary if you find it?'),
(402,'Should kids be allowed to quit hobbies?'),
(403,'Should AI be allowed to replace teachers?'),
(404,'Is it acceptable to have a nap at a party?'),
(405,'Should you live with your uni friends after graduating?'),
(406,'Would you rather have a dog that talks or a cat that sings?'),
(407,'Should you return extra change at a shop?'),
(408,'Is the library the best place to study?'),
(409,'Should people get paid to look after their own parents?'),
(410,'Should you ever read your friend’s texts if they leave their phone open?'),
(411,'Are video games art?'),
(412,'Would you rather be stuck in a lift or on a broken-down train?'),
(413,'Should couples have a joint Netflix account?'),
(414,'Is it acceptable to sing loudly in your car at traffic lights?'),
(415,'Is it okay to date someone straight after a breakup?'),
(416,'Should you always wear a coat when you go out?'),
(417,'Should you use emojis at work?'),
(418,'Should you pay off debt or save first?'),
(419,'Is it okay to buy fake designer?'),
(420,'Is it cute when couples finish each other’s sentences?'),
(421,'Should students be able to grade their lecturers?'),
(422,'Should online bullies face criminal charges?'),
(423,'Would you rather lose your memory or your sight?'),
(424,'Should you go to a party your ex will be at?'),
(425,'Should you invite everyone in the group to your birthday?'),
(426,'Is it acceptable to wear trainers to a wedding?'),
(427,'Should influencers have to be over 18?'),
(428,'Should you try to stay friends with everyone from school?'),
(429,'Is it okay to steal a friend’s style?'),
(430,'Should you ditch a friend who’s always negative?'),
(431,'Would you rather go back to school or never retire?'),
(432,'Should uni be free?'),
(433,'Is the book always better than the film?'),
(434,'Should you send food back if it’s not right?'),
(435,'Should you eat a KitKat finger by finger or bite straight in?'),
(436,'Is it acceptable to put milk in tea before the water?'),
(437,'Should exams be replaced by coursework?'),
(438,'Is it better to rent or buy?'),
(439,'Should you have a joint birthday party with a friend?'),
(440,'Is it weird to eat alone in a restaurant?'),
(441,'Should apprenticeships be valued as much as degrees?'),
(442,'Would you rather work from a beach or a mountain cabin?'),
(443,'Is it okay to use a fake name in Starbucks?'),
(444,'Should kids get presents on their siblings’ birthdays?'),
(445,'Should employers pay for staff therapy?'),
(446,'Would you rather be able to talk to animals or speak every language?'),
(447,'Would you rather have a talking dog or a flying car?'),
(448,'Should you post your relationship on social media?'),
(449,'Would you rather be the best player on a bad team or the worst on a great team?'),
(450,'Should grandparents have rights to see their grandkids?'),
(451,'Would you rather explore space or the deep sea?'),
(452,'Should you cook for yourself every day?'),
(453,'Is a good friend someone who tells you what you want to hear?'),
(454,'Should you leave a job you love for more money?'),
(455,'Is it okay to bring a friend to a party you were invited to?'),
(456,'Should you be paid for overtime?'),
(457,'Should employers stop asking for degrees?'),
(458,'Would you rather have a chef or a cleaner?'),
(459,'Should you accept a friend request from your manager?'),
(460,'Is it okay to keep a secret from your partner for a friend?'),
(461,'Should restaurants charge for tap water?'),
(462,'Should you be friends with your ex’s friends after a breakup?'),
(463,'Should you give a stranger your phone to make a call?'),
(464,'Is it okay to secretly record a conversation?'),
(465,'Should parents give all their kids the same inheritance?'),
(466,'Should friends split the cost of a pizza equally?'),
(467,'Should group chats have rules?'),
(468,'Is it rude to answer a question with a question?'),
(469,'Should phones be banned at the dinner table?'),
(470,'Should everyone learn first aid?'),
(471,'Is a straw better for drinking than a glass?'),
(472,'Should men wear makeup?'),
(473,'Is a long engagement a red flag?'),
(474,'Would you rather live by the beach or in the mountains?'),
(475,'Should you give money to people begging on the street?'),
(476,'Would you rather have free food or free travel forever?'),
(477,'Is cheese and pickle the best sandwich?'),
(478,'Is a cheese toastie better with ham or just cheese?'),
(479,'Should 9am lectures be banned?'),
(480,'Would you rather be famous or be the best friend of someone famous?'),
(481,'Is it okay to be friends with someone your best friend hates?'),
(482,'Should you sell a friend’s gift if you don’t like it?'),
(483,'Should you post on social media every day?'),
(484,'Is working from home better than the office?'),
(485,'Is it ever okay to hit someone?'),
(486,'Should you give up your seat on the bus for anyone older?'),
(487,'Is it okay to keep gifts from an ex?'),
(488,'Should parents share their kids’ photos online?'),
(489,'Should you tell your boss you’re interviewing elsewhere?'),
(490,'Would you rather always tell the truth or always lie?'),
(491,'Should siblings borrow each other’s clothes?'),
(492,'Should you ever let a friend’s partner stay over without your friend?'),
(493,'Is it okay to cancel plans for a date?'),
(494,'Is it okay to lie to get a job?'),
(495,'Would you rather have more time or more money?'),
(496,'Would you rather have a perfect memory or perfect looks?'),
(497,'Is it okay to be jealous in a relationship?'),
(498,'Is it okay to have a crush on your friend’s partner?'),
(499,'Is it better to shop online or in store?'),
(500,'Would you rather your parents see your search history or your texts?'),
(501,'Is a thumb a finger?'),
(502,'Would you want to know the day you’ll die?'),
(503,'Would you rather be a kid again or skip to retirement?'),
(504,'Is it okay to break a promise to protect someone?'),
(505,'Is it okay to break up with someone just before their birthday?'),
(506,'Would you rather know the truth or stay happy?'),
(507,'Should self-driving cars be allowed on UK roads?'),
(508,'Should you dress for comfort or style?'),
(509,'Should kids have their own TV in their room?'),
(510,'Is it acceptable to wear socks with sandals?'),
(511,'Should you lend your car to a friend?'),
(512,'Is it okay to lie about why you’re leaving a job?'),
(513,'Are influencers bad role models?'),
(514,'Is it okay to look up your partner’s ex online?'),
(515,'Would you rather have a famous name or a unique name?'),
(516,'Should schools teach about relationships and consent?'),
(517,'Would you rather live in the past or the future?'),
(518,'Would you rather lose all your money or all your photos?'),
(519,'Is it okay to cry at work?'),
(520,'Should you make your bed every morning?'),
(521,'Will robots take most jobs in 20 years?'),
(522,'Is a couple’s matching outfit cute?'),
(523,'Should you tell your partner’s family about your arguments?'),
(524,'Is Monopoly a fun game?'),
(525,'Should kids be paid for doing chores?'),
(526,'Would you rather your partner be famous or your best friend be famous?'),
(527,'Should you go vegetarian for the planet?'),
(528,'Should AI be allowed to make films?'),
(529,'Should you date someone with very different politics?'),
(530,'Should students live at home to save money?'),
(531,'Should you wash fruit before eating it?'),
(532,'Should couples go on holidays with other couples?'),
(533,'Should you post an ex after you break up?'),
(534,'Is TikTok better than YouTube?'),
(535,'Should you tell a friend they’re being underpaid?'),
(536,'Is it rude to be on your phone when someone is talking to you?'),
(537,'Is it rude to wear sunglasses while talking to someone?'),
(538,'Should you keep your friend’s secret even if it hurts someone?'),
(539,'Should you get back with an ex who’s “changed”?'),
(540,'Should your employer pay for your commute?'),
(541,'Should cash be scrapped completely?'),
(542,'Should you study what you love or what pays?'),
(543,'Should you go to a job interview you don’t want?'),
(544,'Should you share your food with friends?'),
(545,'Is it okay to have a separate group chat without one friend?'),
(546,'Should you be able to buy your way out of jury duty?'),
(547,'Should siblings share a bedroom?'),
(548,'Is reading the comments better than the actual post?'),
(549,'Should you tell your friends when you get a big pay rise?'),
(550,'Is it okay to pretend to like a gift?');
insert into public.email_q_special (md, q) values
('12-24','Is regifting a present ever okay?'),
('12-25','Christmas Day: your family or your partner’s?'),
('12-26','Should you tell someone you hate the present they got you?'),
('12-31','Is it a red flag if your partner goes out without you on New Year’s Eve?'),
('01-01','Are New Year’s resolutions pointless?'),
('01-02','January gym newbies: welcome or annoying?'),
('01-05','Is Dry January worth it?'),
('02-14','Is it a red flag if your partner does nothing for Valentine’s?'),
('04-01','Are pranks on your partner ever actually funny?'),
('09-01','Should school uniforms be scrapped?'),
('10-31','Is a revealing Halloween costume okay when you’re in a relationship?'),
('11-05','Should fireworks be banned for the public?');

-- ───────────────────────────── helpers ─────────────────────────────
create or replace function public.email_cfg(key text) returns text
language sql stable security definer set search_path = public as $$ select v from email_config where k = key $$;

create or replace function public.email_esc(s text) returns text
language sql immutable as $$
  select replace(replace(replace(replace(replace(coalesce(s,''),'&','&amp;'),'<','&lt;'),'>','&gt;'),'"','&quot;'),'''','&#39;')
$$;

create or replace function public.email_today() returns date
language sql stable as $$ select (now() at time zone 'Europe/London')::date $$;

-- Consecutive days ending today (or yesterday, if today isn't played yet).
create or replace function public.email_streak(days date[]) returns int
language plpgsql stable as $$
declare d date := email_today(); n int := 0;
begin
  if days is null then return 0; end if;
  if not (d = any(days)) then d := d - 1; end if;
  while d = any(days) loop n := n + 1; d := d - 1; end loop;
  return n;
end $$;

create or replace function public.email_question() returns text
language sql stable security definer set search_path = public as $$
  select coalesce(
    (select q from email_q_special where md = to_char(email_today(), 'MM-DD')),
    (select q from email_q where n = (((email_today() - date '2026-11-30') % (select count(*) from email_q)::int)
                                      + (select count(*) from email_q)::int) % (select count(*) from email_q)::int))
$$;

-- One game row in the email.
create or replace function public.email_row(dot text, round boolean, name text, line text, url text, nudge boolean, last boolean) returns text
language sql immutable as $$
  select format(
'<tr><td style="padding:16px 0;%s"><table role="presentation" width="100%%" cellpadding="0" cellspacing="0"><tr>
<td width="16" valign="top" style="padding-top:5px"><div style="width:12px;height:12px;border-radius:%s;background:%s"></div></td>
<td style="padding-left:10px"><div style="font:700 16px Helvetica,Arial,sans-serif;color:#ffffff">%s</div><div style="font-size:13px;color:%s;margin-top:3px">%s</div></td>
<td align="right"><a href="%s" style="display:inline-block;white-space:nowrap;padding:9px 14px;border-radius:10px;background:%s;color:%s;font:700 13px Helvetica,Arial,sans-serif;text-decoration:none">%s</a></td>
</tr></table></td></tr>',
    case when last then '' else 'border-bottom:1px solid #24212E' end,
    case when round then '6px' else '3px' end, dot, name,
    case when nudge then '#FF8A6A' else '#B8B6C6' end, line, url,
    case when nudge then '#39FF88' else '#2A2735' end, case when nudge then '#02140A' else '#ffffff' end,
    case when nudge then 'Try it ▸' else 'Play ▸' end)
$$;

-- The frame every email shares: logo, your content, today's argument, the big button and the unsubscribe footer.
create or replace function public.email_shell(pre text, tag text, inner_html text, token uuid) returns text
language sql stable security definer set search_path = public as $$
  select format(
'<!doctype html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="color-scheme" content="dark"><title>Controversy</title></head>
<body style="margin:0;padding:0;background:#08070B">
<div style="display:none;max-height:0;overflow:hidden">%s</div>
<table role="presentation" width="100%%" cellpadding="0" cellspacing="0" style="background:#08070B"><tr><td align="center" style="padding:24px 14px 40px">
<table role="presentation" width="100%%" cellpadding="0" cellspacing="0" style="max-width:520px;font-family:Helvetica,Arial,sans-serif;color:#F7F6FB">
<tr><td style="padding:6px 4px 22px"><a href="%s"><img src="%s/email-logo.png" width="200" height="26" alt="CONTROVERSY" style="display:inline-block;border:0;color:#ffffff;font:700 22px Helvetica,Arial"></a>
<span style="float:right;font:700 11px Helvetica,Arial,sans-serif;letter-spacing:.14em;color:#8C8A9C;padding-top:8px">%s</span></td></tr>
%s
<tr><td style="padding:22px 0 0"><table role="presentation" width="100%%" cellpadding="0" cellspacing="0"><tr><td style="border-radius:22px;padding:22px 24px;background:#1A0E2A;border:1px solid #3A2560">
<div style="font:700 11px Helvetica,Arial,sans-serif;letter-spacing:.16em;color:#C9A3FF">TODAY&#39;S ARGUMENT</div>
<div style="font:700 21px/1.3 Helvetica,Arial,sans-serif;color:#ffffff;margin-top:8px">%s</div>
<div style="font-size:13px;color:#B8B6C6;margin-top:8px">Pick a side and see who agrees.</div></td></tr></table></td></tr>
<tr><td align="center" style="padding:26px 0 8px"><a href="%s" style="display:block;padding:18px 20px;border-radius:16px;background:#FFD60A;color:#1A1500;font:700 18px Helvetica,Arial,sans-serif;text-align:center;text-decoration:none">Play today&#39;s games ▸</a></td></tr>
<tr><td align="center" style="font-size:13px;color:#8C8A9C;padding-top:6px">New games drop every midnight at controversy.fyi</td></tr>
<tr><td style="padding:34px 8px 0;text-align:center;font-size:12px;line-height:1.6;color:#6E6C7E">You&#39;re getting this because you made a free Controversy account.<br>One email every 3 days, nothing else.<br><a href="%s/unsubscribe.html?t=%s" style="color:#B8B6C6">Unsubscribe in one tap</a></td></tr>
</table></td></tr></table></body></html>',
    email_esc(pre), email_cfg('site'), email_cfg('site'), tag, inner_html,
    email_esc(email_question()), email_cfg('site'), email_cfg('site'), token)
$$;

-- ───────────────────────────── the 3-day check-in ─────────────────────────────
create or replace function public.email_checkin(uid uuid, out subject text, out html text, out body_text text)
language plpgsql stable security definer set search_path = public as $$
declare
  t date := email_today(); w date := email_today() - 2; site text := email_cfg('site');
  nm text; tok uuid; pts bigint; rnk bigint; gain bigint := 0; st int; any3 boolean;
  aod_d date[]; ror_d date[]; otm_d date[]; wst_d date[]; enc_d date[];
  a3 int; r3 int; o_n int; o_best int; o_fact int; o_ok boolean; w_n int; w_ok int; w_best int; e_n int; e_best int; e_secs numeric;
  hero text; rows text; pre text; stats text;
begin
  select p.username into nm from profiles p where p.user_id = uid;
  nm := nullif(nm,'');
  select token into tok from email_prefs where user_id = uid;

  select array_agg(distinct (created_at at time zone 'Europe/London')::date) into aod_d from votes where user_id = uid;
  select array_agg(distinct (created_at at time zone 'Europe/London')::date) into ror_d from ror_answers where user_id = uid;
  select array_agg(distinct (created_at at time zone 'Europe/London')::date) into otm_d from otm_plays where user_id = uid;
  select array_agg(distinct (created_at at time zone 'Europe/London')::date) into wst_d from wst_plays where user_id = uid;
  select array_agg(distinct (created_at at time zone 'Europe/London')::date) into enc_d from enc_plays where user_id = uid;
  st := email_streak(array(select unnest(coalesce(aod_d,'{}')||coalesce(ror_d,'{}')||coalesce(otm_d,'{}')||coalesce(wst_d,'{}')||coalesce(enc_d,'{}'))));

  a3 := (select count(*) from unnest(coalesce(aod_d,'{}')) d where d >= w);
  r3 := (select count(*) from unnest(coalesce(ror_d,'{}')) d where d >= w);
  select count(*), max(score) into o_n, o_best from otm_plays where user_id = uid and (created_at at time zone 'Europe/London')::date >= w;
  select fact_n, solved into o_fact, o_ok from otm_plays where user_id = uid and (created_at at time zone 'Europe/London')::date >= w order by score desc limit 1;
  select count(*), count(*) filter (where solved), max(score) into w_n, w_ok, w_best from wst_plays where user_id = uid and (created_at at time zone 'Europe/London')::date >= w;
  select count(*), max(score) filter (where solved), min(secs) filter (where solved) into e_n, e_best, e_secs from enc_plays where user_id = uid and (created_at at time zone 'Europe/London')::date >= w;
  any3 := a3 + r3 + o_n + w_n + e_n > 0;

  -- leaderboard (only accounts with a username are on it)
  select l.points into pts from lb_points() l where l.user_id = uid;
  if pts is not null then select count(*) + 1 into rnk from lb_points() l where l.points > pts; end if;
  gain := 10 * a3
    + 10 * (select count(*) from (select 1 from ror_answers where user_id = uid and (created_at at time zone 'Europe/London')::date >= w
                                  group by (created_at at time zone 'Europe/London')::date having count(*) >= 5) d)
    + coalesce((select sum(10 + s / 10) from (select distinct on ((created_at at time zone 'Europe/London')::date) score s from otm_plays
                where user_id = uid and (created_at at time zone 'Europe/London')::date >= w order by (created_at at time zone 'Europe/London')::date, created_at) d), 0)
    + coalesce((select sum(10 + s / 20) from (select distinct on ((created_at at time zone 'Europe/London')::date) score s from wst_plays
                where user_id = uid and (created_at at time zone 'Europe/London')::date >= w order by (created_at at time zone 'Europe/London')::date, created_at) d), 0)
    + coalesce((select sum(10 + s / 20) from (select distinct on ((created_at at time zone 'Europe/London')::date) score s from enc_plays
                where user_id = uid and (created_at at time zone 'Europe/London')::date >= w order by (created_at at time zone 'Europe/London')::date, created_at) d), 0);

  -- headline, subject and preview text depend on how they're doing
  if st >= 2 then
    subject := case when nm is null then format('🔥 Your %s-day streak is on the line', st) else format('🔥 %s, your %s-day streak is on the line', nm, st) end;
    hero := format('You&#39;re on a <span style="color:#FFD60A">%s-day streak</span> 🔥<br>Don&#39;t let it die today.', st);
    pre := format('Your %s-day streak is still alive. Today''s 5 games are waiting.', st);
  elsif st = 1 then
    subject := coalesce(nm || ', keep', 'Keep') || ' it going today 🔥';
    hero := 'You played yesterday.<br><span style="color:#FFD60A">Play today</span> and start a streak 🔥';
    pre := 'One more day and it''s a streak. Today''s 5 games are waiting.';
  elsif any3 then
    subject := coalesce(nm || ', your', 'Your') || ' streak ended. Start a new one today';
    hero := 'Your streak ended 💔<br><span style="color:#FFD60A">Start a new one today.</span>';
    pre := 'Today''s 5 games are waiting. Start a new streak.';
  else
    subject := 'We miss you' || coalesce(', ' || nm, '') || ' 👀 5 new games are waiting';
    hero := 'We miss you 👀<br><span style="color:#FFD60A">5 new games</span> are waiting.';
    pre := 'New games drop every midnight. Come see what you missed.';
  end if;

  stats := format(
'<table role="presentation" width="100%%" cellpadding="0" cellspacing="0" style="margin-top:22px"><tr>
<td width="33%%" style="background:#0E0D13;border-radius:14px;padding:14px 8px;text-align:center"><div style="font:700 26px Helvetica,Arial,sans-serif;color:#FFD60A">%s</div><div style="font:700 10px Helvetica,Arial,sans-serif;letter-spacing:.12em;color:#8C8A9C;margin-top:4px">POINTS</div></td>
<td width="8" style="width:8px;min-width:8px;font-size:0">&nbsp;</td>
<td width="33%%" style="background:#0E0D13;border-radius:14px;padding:14px 8px;text-align:center"><div style="font:700 26px Helvetica,Arial,sans-serif;color:#ffffff">%s</div><div style="font:700 10px Helvetica,Arial,sans-serif;letter-spacing:.12em;color:#8C8A9C;margin-top:4px">LEADERBOARD</div></td>
<td width="8" style="width:8px;min-width:8px;font-size:0">&nbsp;</td>
<td width="33%%" style="background:#0E0D13;border-radius:14px;padding:14px 8px;text-align:center"><div style="font:700 26px Helvetica,Arial,sans-serif;color:#39FF88">+%s</div><div style="font:700 10px Helvetica,Arial,sans-serif;letter-spacing:.12em;color:#8C8A9C;margin-top:4px">IN 3 DAYS</div></td>
</tr></table>',
    coalesce(to_char(pts, 'FM999,999,990'), '—'), coalesce('#' || to_char(rnk, 'FM999,999,990'), '—'), to_char(gain, 'FM999,999,990'));

  rows :=
    email_row('#B03CFF', false, 'Argument of the Day',
      case when aod_d is null then 'Not played yet. Pick a side today' when a3 = 0 then 'No votes in 3 days. Pick a side today' else format('Voted %s of 3 days', a3) end
        || case when email_streak(aod_d) > 0 then format(' · <b style="color:#FFD60A">🔥 %s</b>', email_streak(aod_d)) else '' end,
      site || '/aod.html', aod_d is null, false)
 || email_row('#FFD60A', false, 'Read the Room',
      case when ror_d is null then 'Not played yet. Read today&#39;s room' when r3 = 0 then 'Not played in 3 days. Read today&#39;s room' else format('Played %s of 3 days', r3) end
        || case when email_streak(ror_d) > 0 then format(' · <b style="color:#FFD60A">🔥 %s</b>', email_streak(ror_d)) else '' end,
      site || '/ror.html', ror_d is null, false)
 || email_row('#2E8BFF', true, 'Off the Map',
      case when otm_d is null then 'Not played yet. Today&#39;s country is waiting' when o_n = 0 then 'Not played in 3 days. Today&#39;s country is waiting'
           when o_ok then format('Best: <b style="color:#ffffff">%s</b> / 600 · found it on fact %s%s', o_best, o_fact, case when o_fact = 1 then ' 🎯' else '' end)
           else 'The mystery country got away. Try today&#39;s' end,
      site || '/otm.html', otm_d is null, false)
 || email_row('#E0453A', true, 'Who Silenced Them?',
      case when wst_d is null then 'Not played yet. A new case is waiting' when w_n = 0 then 'Not played in 3 days. A new case is waiting'
           when w_ok = 0 then format('%s of %s cases solved. The killer walked free', w_ok, w_n)
           else format('%s of %s cases solved · best <b style="color:#ffffff">%s</b>', w_ok, w_n, to_char(w_best, 'FM9,990')) end,
      site || '/wst.html', wst_d is null, false)
 || email_row('#39FF88', true, 'Encrypted',
      case when enc_d is null then 'Not played yet. Today&#39;s message is waiting 🔐'
           when e_n = 0 then 'Not played in 3 days. Today&#39;s message is waiting 🔐'
           when e_best is null then 'No messages cracked yet. Today&#39;s could be the one'
           else format('Best: <b style="color:#ffffff">%s</b> / 1000 · fastest %ss', e_best, to_char(e_secs, 'FM990.0')) end,
      site || '/enc.html', enc_d is null, true);

  html := email_shell(pre, '3-DAY CHECK-IN', format(
'<tr><td style="background:#16141D;border:1px solid #2A2735;border-radius:22px;padding:26px 24px 24px">
<p style="margin:0;font-size:15px;color:#B8B6C6">Hey%s 👋</p>
<p style="margin:10px 0 0;font:700 30px/1.15 Helvetica,Arial,sans-serif;color:#ffffff">%s</p>%s</td></tr>
<tr><td style="padding:26px 4px 10px;font:700 12px Helvetica,Arial,sans-serif;letter-spacing:.16em;color:#8C8A9C">YOUR GAMES · LAST 3 DAYS</td></tr>
<tr><td style="background:#16141D;border:1px solid #2A2735;border-radius:22px;padding:4px 18px"><table role="presentation" width="100%%" cellpadding="0" cellspacing="0">%s</table></td></tr>',
    coalesce(' <b style="color:#ffffff">' || email_esc(nm) || '</b>', ''), hero, stats, rows), tok);

  body_text := format(E'Hey%s,\n\n%s\n\nPoints: %s · Leaderboard: %s · +%s in the last 3 days\n\nToday''s argument: %s\n\nPlay today''s games: %s\n\nUnsubscribe: %s/unsubscribe.html?t=%s',
    coalesce(' ' || nm, ''), replace(regexp_replace(regexp_replace(hero, '<br>', ' ', 'g'), '<[^>]+>', '', 'g'), '&#39;', ''''),
    coalesce(pts::text, '—'), coalesce('#' || rnk, '—'), gain, email_question(), site, site, tok);
end $$;

-- ───────────────────────────── the welcome email ─────────────────────────────
create or replace function public.email_welcome(uid uuid, out subject text, out html text, out body_text text)
language plpgsql stable security definer set search_path = public as $$
declare site text := email_cfg('site'); tok uuid;
begin
  select token into tok from email_prefs where user_id = uid;
  subject := 'Welcome to Controversy 👋 Your 5 games are ready';
  html := email_shell('You''re in. 5 new games every midnight, and your scores every 3 days.', 'WELCOME', format(
'<tr><td style="background:#16141D;border:1px solid #2A2735;border-radius:22px;padding:26px 24px 24px">
<p style="margin:0;font-size:15px;color:#B8B6C6">Welcome 👋</p>
<p style="margin:10px 0 0;font:700 30px/1.15 Helvetica,Arial,sans-serif;color:#ffffff">You&#39;re in.<br><span style="color:#FFD60A">5 new games</span> drop every midnight.</p>
<p style="margin:14px 0 0;font-size:15px;line-height:1.5;color:#B8B6C6">Your streaks and points are saved to your account now. Every 3 days we&#39;ll email you how you&#39;re doing.</p></td></tr>
<tr><td style="padding:26px 4px 10px;font:700 12px Helvetica,Arial,sans-serif;letter-spacing:.16em;color:#8C8A9C">THE GAMES</td></tr>
<tr><td style="background:#16141D;border:1px solid #2A2735;border-radius:22px;padding:4px 18px"><table role="presentation" width="100%%" cellpadding="0" cellspacing="0">%s</table></td></tr>',
    email_row('#B03CFF', false, 'Argument of the Day', 'Pick a side. See who agrees.', site || '/aod.html', false, false)
 || email_row('#FFD60A', false, 'Read the Room', 'Slide your answer. See where everyone landed.', site || '/ror.html', false, false)
 || email_row('#2E8BFF', true, 'Off the Map', '5 facts. 1 mystery country. 3 minutes.', site || '/otm.html', false, false)
 || email_row('#E0453A', true, 'Who Silenced Them?', 'A new murder every day. 8 minutes to name the killer.', site || '/wst.html', false, false)
 || email_row('#39FF88', true, 'Encrypted', 'A secret message. No key. 30 seconds.', site || '/enc.html', false, true)), tok);
  body_text := format(E'Welcome to Controversy!\n\n5 new games drop every midnight: Argument of the Day, Read the Room, Off the Map, Who Silenced Them? and Encrypted.\nEvery 3 days we''ll email your scores and streaks.\n\nPlay: %s\n\nUnsubscribe: %s/unsubscribe.html?t=%s', site, site, tok);
end $$;

-- ───────────────────────────── sending ─────────────────────────────
create or replace function public.email_send(uid uuid, subject text, html text, body_text text) returns bigint
language plpgsql security definer set search_path = public as $$
declare addr text; key text; tok uuid; rid bigint;
begin
  select email into addr from auth.users where id = uid;
  select decrypted_secret into key from vault.decrypted_secrets where name = 'resend_api_key';
  if addr is null or key is null then return null; end if;
  select token into tok from email_prefs where user_id = uid;
  select net.http_post(
    url := 'https://api.resend.com/emails',
    headers := jsonb_build_object('Authorization', 'Bearer ' || key, 'Content-Type', 'application/json'),
    body := jsonb_build_object('from', email_cfg('from'), 'to', jsonb_build_array(addr), 'subject', subject, 'html', html, 'text', body_text,
            'headers', jsonb_build_object('List-Unsubscribe', '<' || email_cfg('site') || '/unsubscribe.html?t=' || tok || '>'))
  ) into rid;
  return rid;
end $$;
revoke all on function public.email_send(uuid, text, text, text) from public, anon, authenticated;

-- Every 5 minutes: welcome anyone who confirmed their account since emails were switched on.
create or replace function public.email_run_welcome() returns int
language plpgsql security definer set search_path = public as $$
declare r record; m record; n int := 0;
begin
  if not exists (select 1 from vault.decrypted_secrets where name = 'resend_api_key') then return 0; end if;
  insert into email_prefs (user_id)
    select u.id from auth.users u
    where u.email is not null and not coalesce(u.is_anonymous, false) and u.email_confirmed_at is not null
      and u.created_at >= email_cfg('start_at')::timestamptz
  on conflict (user_id) do nothing;
  for r in select p.user_id from email_prefs p where p.welcomed_at is null and p.subscribed order by p.created_at limit 40 loop
    select * into m from email_welcome(r.user_id);
    perform email_send(r.user_id, m.subject, m.html, m.body_text);
    update email_prefs set welcomed_at = now(), last_sent = now() where user_id = r.user_id;
    n := n + 1;
  end loop;
  return n;
end $$;

-- Every day at 15:30 UK time: the check-in for everyone whose last email was 3 days ago.
create or replace function public.email_run_checkins(force boolean default false) returns int
language plpgsql security definer set search_path = public as $$
declare r record; m record; n int := 0;
begin
  if not exists (select 1 from vault.decrypted_secrets where name = 'resend_api_key') then return 0; end if;
  if not force and extract(hour from now() at time zone 'Europe/London') <> 15 then return 0; end if;
  for r in select p.user_id from email_prefs p
           where p.subscribed and p.welcomed_at is not null and p.last_sent < now() - interval '70 hours'
           order by p.last_sent limit 90 loop
    select * into m from email_checkin(r.user_id);
    perform email_send(r.user_id, m.subject, m.html, m.body_text);
    update email_prefs set last_sent = now() where user_id = r.user_id;
    n := n + 1;
  end loop;
  return n;
end $$;
revoke all on function public.email_cfg(text) from public, anon, authenticated;
revoke all on function public.email_shell(text, text, text, uuid) from public, anon, authenticated;
revoke all on function public.email_run_welcome() from public, anon, authenticated;
revoke all on function public.email_run_checkins(boolean) from public, anon, authenticated;
revoke all on function public.email_checkin(uuid) from public, anon, authenticated;
revoke all on function public.email_welcome(uuid) from public, anon, authenticated;

-- The unsubscribe page calls these. The token in the link is the only key, so nobody can unsubscribe someone else.
create or replace function public.email_unsubscribe(t uuid) returns boolean
language sql security definer set search_path = public as $$
  with u as (update email_prefs set subscribed = false where token = t returning 1) select exists(select 1 from u)
$$;
create or replace function public.email_resubscribe(t uuid) returns boolean
language sql security definer set search_path = public as $$
  with u as (update email_prefs set subscribed = true where token = t returning 1) select exists(select 1 from u)
$$;
revoke all on function public.email_unsubscribe(uuid) from public;
revoke all on function public.email_resubscribe(uuid) from public;
grant execute on function public.email_unsubscribe(uuid) to anon, authenticated;
grant execute on function public.email_resubscribe(uuid) to anon, authenticated;

-- The timers. 15:30 UK is 15:30 in winter and 14:30 in summer (UTC), so both are scheduled and the function checks the UK hour.
select cron.schedule('cv-email-welcome', '*/5 * * * *', 'select public.email_run_welcome()');
select cron.schedule('cv-email-checkin', '30 14,15 * * *', 'select public.email_run_checkins()');
