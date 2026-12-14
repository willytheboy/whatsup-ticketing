-- Covers for the real listings (v0.9.2): Creative Commons photos from Flickr, found through Openverse and chosen by eye.
-- Artist photos only where a licensed one exists (Nancy Ajram, Georges Wassouf); otherwise an image of the kind of
-- event with no recognisable face, so nobody is mistaken for the performer. Images are shown from Flickr; the credit
-- names the photographer and licence, and its last part links to the original photo page (shown on the listing).
-- Organisers' posters are not used: they are the organisers' copyright. Replace a cover when an organiser sends one.
update events e set cover_url = v.url, credit = v.credit from (values
  ('beirut-chants-2026', 'https://live.staticflickr.com/43/77932669_687a393913.jpg', 'Photo: austinevan · CC BY 2.0 · Flickr · https://www.flickr.com/photos/19762676@N00/77932669'),
  ('christmas-around-the-world-2026', 'https://live.staticflickr.com/5527/11514842004_15f1bd0f80_b.jpg', 'Photo: Migle Seikyte · CC BY-SA 2.0 · Flickr · https://www.flickr.com/photos/69668444@N03/11514842004'),
  ('noel-wonders-2026', 'https://live.staticflickr.com/3295/3099699665_9e5599e001_b.jpg', 'Photo: kevin dooley · CC BY 2.0 · Flickr · https://www.flickr.com/photos/12836528@N00/3099699665'),
  ('batroun-christmas-enchanted-forest', 'https://live.staticflickr.com/3921/14848574611_e083421373_b.jpg', 'Photo: archer10 (Dennis) · CC BY-SA 2.0 · Flickr · https://www.flickr.com/photos/22490717@N02/14848574611'),
  ('batroun-ice-rink-2026', 'https://live.staticflickr.com/2893/10815732483_4901280814.jpg', 'Photo: XTRAICE · CC BY 2.0 · Flickr · https://www.flickr.com/photos/53337600@N02/10815732483'),
  ('byblos-christmas-box-2026', 'https://live.staticflickr.com/65535/49566232806_4e1c69e676_b.jpg', 'Photo: Following Hadrian · CC BY-SA 2.0 · Flickr · https://www.flickr.com/photos/41523983@N08/49566232806'),
  ('fusion-cirque-du-liban', 'https://live.staticflickr.com/8482/8226786795_d8a3b91839_b.jpg', 'Photo: D-Stanley · CC BY 2.0 · Flickr · https://www.flickr.com/photos/79721788@N00/8226786795'),
  ('marwan-khoury-casino-2026', 'https://live.staticflickr.com/4076/4946114680_d1f08b637f_b.jpg', 'Photo: Photo Cindy · CC0 · Flickr · https://www.flickr.com/photos/13631562@N00/4946114680'),
  ('nancy-ajram-nancy-around-the-world', 'https://live.staticflickr.com/4564/38508828031_a390413ee2_b.jpg', 'Photo: dianafarroukh · CC BY 2.0 · Flickr · https://www.flickr.com/photos/148874807@N06/38508828031'),
  ('guy-manoukian-christmas-in-beirut', 'https://live.staticflickr.com/2196/2238013906_24ee355d67_b.jpg', 'Photo: esbie · CC BY 2.0 · Flickr · https://www.flickr.com/photos/13886756@N03/2238013906'),
  ('nemr-20-years-stand-up', 'https://live.staticflickr.com/2258/2256561258_1e0719c0bc.jpg', 'Photo: daskerst · CC BY 2.0 · Flickr · https://www.flickr.com/photos/22876863@N08/2256561258'),
  ('abeer-nehme-christmas-night', 'https://live.staticflickr.com/169/403750211_e7a2d123f9_b.jpg', 'Photo: ZeroOne · CC BY-SA 2.0 · Flickr · https://www.flickr.com/photos/70591690@N00/403750211'),
  ('maritta-hallani-wrapped-in-christmas', 'https://live.staticflickr.com/3201/3119155890_084cc524b1_b.jpg', 'Photo: jenny downing · CC BY 2.0 · Flickr · https://www.flickr.com/photos/7941044@N06/3119155890'),
  ('rafca-fares-gilbert-rahbani-holiday', 'https://live.staticflickr.com/3733/9481014999_e561c50518_b.jpg', 'Photo: zaimoku_woodpile · CC BY 2.0 · Flickr · https://www.flickr.com/photos/11250735@N07/9481014999'),
  ('adriatique-forever-beirut', 'https://live.staticflickr.com/6/8972422_d44db3e83b_b.jpg', 'Photo: visual velocity pc · CC BY 2.0 · Flickr · https://www.flickr.com/photos/44396549@N00/8972422'),
  ('georges-wassouf-casino-2026', 'https://live.staticflickr.com/2672/4138976815_fd939d80bb.jpg', 'Photo: AL-ZAYER · CC BY 2.0 · Flickr · https://www.flickr.com/photos/33902066@N00/4138976815'),
  ('ahmad-saad-opra-2026', 'https://live.staticflickr.com/2304/2068433063_fd064edfe2_b.jpg', 'Photo: DanBrady · CC BY 2.0 · Flickr · https://www.flickr.com/photos/11853009@N07/2068433063'),
  ('khyel-sahra-casino', 'https://live.staticflickr.com/3195/2766832859_f02ee5a79f_b.jpg', 'Photo: RodneyRamsey · CC BY 2.0 · Flickr · https://www.flickr.com/photos/66148700@N00/2766832859'),
  ('book-of-wonders-casino', 'https://live.staticflickr.com/65535/48724430083_b699beaaf2_b.jpg', 'Photo: GeorgeTan#2...INACTIVE NOW · Public domain · Flickr · https://www.flickr.com/photos/171425013@N02/48724430083'),
  ('nye-ragheb-alama-opra', 'https://live.staticflickr.com/5282/5311893234_daa1b38177_b.jpg', 'Photo: Derek Keats · CC BY 2.0 · Flickr · https://www.flickr.com/photos/93242958@N00/5311893234'),
  ('nye-kin-house-of-pop-bisou', 'https://live.staticflickr.com/8009/7399120650_e6f6f7792d_b.jpg', 'Photo: JasonParis · CC BY 2.0 · Flickr · https://www.flickr.com/photos/94064020@N00/7399120650'),
  ('nye-naked-minds-oakridge-faqra', 'https://live.staticflickr.com/5008/5311300525_ff783eedd2_b.jpg', 'Photo: Derek Keats · CC BY 2.0 · Flickr · https://www.flickr.com/photos/93242958@N00/5311300525'),
  ('al-shaar-mousikar-wal-andalib', 'https://live.staticflickr.com/5224/5593725727_26b2408948_b.jpg', 'Photo: fusion-of-horizons · CC BY 2.0 · Flickr · https://www.flickr.com/photos/9019841@N08/5593725727'),
  ('techno-kids-new-year', 'https://live.staticflickr.com/5199/7399125368_f86d123420_b.jpg', 'Photo: JasonParis · CC BY 2.0 · Flickr · https://www.flickr.com/photos/94064020@N00/7399125368'),
  ('imad-kehdy-17', 'https://live.staticflickr.com/3248/3074887475_ce7ed8e608_b.jpg', 'Photo: brokentrinkets · CC BY 2.0 · Flickr · https://www.flickr.com/photos/45795292@N00/3074887475'),
  ('metel-el-aflem-musical', 'https://live.staticflickr.com/3416/3249057879_f1abaac48c_b.jpg', 'Photo: Mickey JT · CC BY 2.0 · Flickr · https://www.flickr.com/photos/21165017@N06/3249057879'),
  ('fady-raidy-live', 'https://live.staticflickr.com/5512/10690288613_f23afab52e_b.jpg', 'Photo: mikecogh · CC BY-SA 2.0 · Flickr · https://www.flickr.com/photos/89165847@N00/10690288613'),
  ('ibrahim-allo-beirut', 'https://live.staticflickr.com/3628/3405608142_ea8656b608_b.jpg', 'Photo: Alan Cleaver · CC BY 2.0 · Flickr · https://www.flickr.com/photos/11121568@N06/3405608142'),
  ('khayal-puppet-theatre-winter', 'https://live.staticflickr.com/212/518738628_374a8538cf_b.jpg', 'Photo: Jim Epler · CC BY 2.0 · Flickr · https://www.flickr.com/photos/71707869@N00/518738628'),
  ('khzene-shady-haber', 'https://live.staticflickr.com/3091/3109297781_32cecea862_b.jpg', 'Photo: mikecogh · CC BY 2.0 · Flickr · https://www.flickr.com/photos/89165847@N00/3109297781'),
  ('herve-vilard-casino', 'https://live.staticflickr.com/3541/3550741931_c90c7e9879_b.jpg', 'Photo: seier+seier · CC BY 2.0 · Flickr · https://www.flickr.com/photos/94852245@N00/3550741931'),
  ('elton-john-experience-musichall', 'https://live.staticflickr.com/3498/3735171010_90582fc99c_b.jpg', 'Photo: Anirudh Koul · CC BY 2.0 · Flickr · https://www.flickr.com/photos/84856173@N00/3735171010'),
  ('a-night-of-romance-usj', 'https://live.staticflickr.com/3808/12255941275_d89c39e0ea_b.jpg', 'Photo: ajay_suresh · CC BY 2.0 · Flickr · https://www.flickr.com/photos/83136374@N05/12255941275'),
  ('alessandro-safina-casino', 'https://live.staticflickr.com/4679/38656787005_2a043e2d26_b.jpg', 'Photo: *rboed* · CC BY 2.0 · Flickr · https://www.flickr.com/photos/92082510@N04/38656787005')
) as v(slug, url, credit)
where e.slug = v.slug and e.tenant_id = (select id from tenants where slug = 'lb');
