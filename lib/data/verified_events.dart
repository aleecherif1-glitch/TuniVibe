import 'package:flutter/material.dart';

import '../models/event.dart';
import '../models/ticket_type.dart';

final verifiedEvents = <Event>[
  Event(
    id: 'jtc-derniere-ligne-droite-2026',
    title: 'Dernière ligne droite',
    category: 'Festivals',
    date: '22 novembre 2026',
    time: '15:00',
    location: 'Théâtre Le 4ème Art',
    governorate: 'Tunis',
    price: 15,
    description:
        'Spectacle programmé dans la catégorie JTC sur la billetterie Teskerti. '
        'Le tarif affiché pour la séance de 15:00 est de 15 DT.',
    colors: [Color(0xFF9B80C8), Color(0xFF5C5DAC)],
    icon: Icons.theater_comedy_rounded,
    attendees: 'Disponibilité à consulter sur la billetterie',
    organizer: 'Journées théâtrales de Carthage',
    imageAsset: 'assets/images/events/jtc_last_line.jpg',
    isConfirmed: true,
    sourceUrl: 'https://teskerti.tn/evenement/derniere-ligne-droite',
    bookingUrl: 'https://teskerti.tn/evenement/derniere-ligne-droite',
    priceNote: 'Séances affichées à 15 DT.',
    startAt: DateTime(2026, 11, 22, 15),
    festivalId: 'jtc-2026',
    ticketInfo: 'Deux séances publiées, 15:00 et 19:00. Billets à 15 DT.',
    ticketTypes: [
      TicketType(
        id: 'ticket-15h',
        name: 'Séance 15:00',
        price: 15,
        localizedNames: {'en': '15:00 screening', 'ar': 'عرض الساعة 15:00'},
      ),
      TicketType(
        id: 'ticket-19h',
        name: 'Séance 19:00',
        price: 15,
        localizedNames: {'en': '19:00 screening', 'ar': 'عرض الساعة 19:00'},
      ),
    ],
    titleTranslations: {
      'fr': 'Dernière ligne droite',
      'en': 'Dernière ligne droite',
      'ar': 'الخط المستقيم الأخير',
    },
    descriptionTranslations: {
      'fr': 'Spectacle programmé dans la catégorie JTC sur la billetterie Teskerti. Le tarif affiché pour la séance de 15:00 est de 15 DT.',
      'en': 'A performance listed in Teskerti’s JTC category. The 15:00 screening is listed at 15 DT.',
      'ar': 'عرض مدرج ضمن فئة أيام قرطاج المسرحية على منصة تيكسكرتي. سعر عرض الساعة 15:00 هو 15 دينارًا تونسيًا.',
    },
    dateTranslations: {
      'fr': '22 novembre 2026',
      'en': '22 November 2026',
      'ar': '22 نوفمبر 2026',
    },
    locationTranslations: {
      'fr': 'Théâtre Le 4ème Art',
      'en': '4th Art Theatre',
      'ar': 'مسرح الفن الرابع',
    },
    ticketInfoTranslations: {
      'fr': 'Deux séances publiées, 15:00 et 19:00. Billets à 15 DT.',
      'en': 'Two screenings listed, 15:00 and 19:00. Tickets are 15 DT.',
      'ar': 'عرضان منشوران، 15:00 و19:00. سعر التذكرة 15 دينارًا.',
    },
    priceNoteTranslations: {
      'fr': 'Séances affichées à 15 DT.',
      'en': 'Screenings listed at 15 DT.',
      'ar': 'العروض منشورة بسعر 15 دينارًا.',
    },
  ),
  Event(
    id: 'yalla-nghani-sfax-2026',
    title: 'Yalla nghani - Sfax',
    category: 'Spectacles',
    date: '27 novembre 2026',
    time: '19:30',
    location: 'Théâtre municipal de Sfax',
    governorate: 'Sfax',
    price: 25,
    description:
        'Spectacle annoncé sur Teskerti à Sfax. Le prix minimum publié est de '
        '25 DT, avec des tarifs différents selon la catégorie de place.',
    colors: [Color(0xFF6798C7), Color(0xFF405A9A)],
    icon: Icons.theater_comedy_rounded,
    attendees: 'Disponibilité à consulter sur la billetterie',
    organizer: 'Organisateur indiqué sur Teskerti',
    imageAsset: 'assets/images/events/yalla_nghani_sfax.jpg',
    isConfirmed: true,
    sourceUrl: 'https://teskerti.tn/evenement/yalla-nghani-sfax',
    bookingUrl: 'https://teskerti.tn/evenement/yalla-nghani-sfax',
    priceNote: 'Tarifs publiés : 25 DT et 35 DT selon la place.',
    startAt: DateTime(2026, 11, 27, 19, 30),
    ticketInfo: 'Tarifs publiés : 25 DT et 35 DT selon la place.',
    ticketTypes: [
      TicketType(
        id: 'balcon',
        name: 'Balcon',
        price: 25,
        localizedNames: {'en': 'Balcony', 'ar': 'شرفة'},
      ),
      TicketType(
        id: 'orchestre',
        name: 'Orchestre',
        price: 35,
        localizedNames: {'en': 'Orchestra', 'ar': 'أوركسترا'},
      ),
    ],
    titleTranslations: {
      'fr': 'Yalla nghani - Sfax',
      'en': 'Yalla nghani - Sfax',
      'ar': 'يلا نغني - صفاقس',
    },
    descriptionTranslations: {
      'fr': 'Spectacle annoncé sur Teskerti à Sfax. Le prix minimum publié est de 25 DT, avec des tarifs différents selon la catégorie de place.',
      'en': 'A show listed on Teskerti in Sfax. The published starting price is 25 DT, with prices varying by seating category.',
      'ar': 'عرض معلن على منصة تيكسكرتي في صفاقس. السعر الأدنى المنشور هو 25 دينارًا تونسيًا، وتختلف الأسعار حسب فئة المقعد.',
    },
    dateTranslations: {
      'fr': '27 novembre 2026',
      'en': '27 November 2026',
      'ar': '27 نوفمبر 2026',
    },
    locationTranslations: {
      'fr': 'Théâtre municipal de Sfax',
      'en': 'Sfax Municipal Theatre',
      'ar': 'المسرح البلدي بصفاقس',
    },
    ticketInfoTranslations: {
      'fr': 'Tarifs publiés : 25 DT et 35 DT selon la place.',
      'en': 'Published prices: 25 DT and 35 DT, depending on seating.',
      'ar': 'الأسعار المنشورة: 25 و35 دينارًا حسب المقعد.',
    },
    priceNoteTranslations: {
      'fr': 'Tarifs publiés : 25 DT et 35 DT selon la place.',
      'en': 'Published prices: 25 DT and 35 DT, depending on seating.',
      'ar': 'الأسعار المنشورة: 25 و35 دينارًا حسب المقعد.',
    },
  ),
  Event(
    id: '100-violons-zied-zouari-2026',
    title: '100 Violons de Zied Zouari',
    category: 'Concerts et musique',
    date: '6 décembre 2026',
    time: '19:00',
    location: 'Théâtre municipal de Tunis',
    governorate: 'Tunis',
    price: 20,
    description:
        'Concert de Zied Zouari annoncé sur Teskerti. Les billets publiés vont '
        'de 20 à 40 DT selon la catégorie de place.',
    colors: [Color(0xFFEE9B68), Color(0xFFCA536E)],
    icon: Icons.music_note_rounded,
    attendees: 'Disponibilité à consulter sur la billetterie',
    organizer: 'Organisateur indiqué sur Teskerti',
    imageAsset: 'assets/images/events/zied_zouari.jpg',
    isConfirmed: true,
    artist: 'Zied Zouari',
    sourceUrl: 'https://teskerti.tn/evenement/100-violons-de-zied-zouari',
    bookingUrl: 'https://teskerti.tn/evenement/100-violons-de-zied-zouari',
    priceNote: 'Tarifs publiés : 20, 30 et 40 DT selon la catégorie.',
    startAt: DateTime(2026, 12, 6, 19),
    ticketInfo: 'Tarifs publiés : 20 DT, 30 DT et 40 DT selon la catégorie.',
    ticketTypes: [
      TicketType(
        id: 'galerie',
        name: 'Galerie',
        price: 20,
        localizedNames: {'en': 'Gallery', 'ar': 'الشرفة'},
      ),
      TicketType(
        id: 'balcon',
        name: 'Balcon',
        price: 30,
        localizedNames: {'en': 'Balcony', 'ar': 'الشرفة'},
      ),
      TicketType(
        id: 'orchestre',
        name: 'Orchestre',
        price: 40,
        localizedNames: {'en': 'Orchestra', 'ar': 'أوركسترا'},
      ),
    ],
    artistIds: ['zied-zouari'],
    titleTranslations: {
      'fr': '100 Violons de Zied Zouari',
      'en': '100 Violins by Zied Zouari',
      'ar': '100 كمان لزياد الزواري',
    },
    descriptionTranslations: {
      'fr': 'Concert de Zied Zouari annoncé sur Teskerti. Les billets publiés vont de 20 à 40 DT selon la catégorie de place.',
      'en': 'A concert by Zied Zouari listed on Teskerti. Published ticket prices range from 20 to 40 DT by seating category.',
      'ar': 'حفل لزياد الزواري معلن على منصة تيكسكرتي. تتراوح أسعار التذاكر المنشورة بين 20 و40 دينارًا تونسيًا حسب فئة المقعد.',
    },
    dateTranslations: {
      'fr': '6 décembre 2026',
      'en': '6 December 2026',
      'ar': '6 ديسمبر 2026',
    },
    locationTranslations: {
      'fr': 'Théâtre municipal de Tunis',
      'en': 'Tunis Municipal Theatre',
      'ar': 'المسرح البلدي بتونس',
    },
    ticketInfoTranslations: {
      'fr': 'Tarifs publiés : 20 DT, 30 DT et 40 DT selon la catégorie.',
      'en': 'Published prices: 20 DT, 30 DT and 40 DT by ticket category.',
      'ar': 'الأسعار المنشورة: 20 و30 و40 دينارًا حسب فئة التذكرة.',
    },
    priceNoteTranslations: {
      'fr': 'Tarifs publiés : 20, 30 et 40 DT selon la catégorie.',
      'en': 'Published prices: 20, 30 and 40 DT by ticket category.',
      'ar': 'الأسعار المنشورة: 20 و30 و40 دينارًا حسب فئة التذكرة.',
    },
  ),
  Event(
    id: 'jcc-2026',
    title: 'Journées cinématographiques de Carthage 2026',
    category: 'Festivals',
    date: 'Dates à confirmer',
    time: 'À confirmer',
    location: 'Tunis — salles à confirmer',
    governorate: 'Tunis',
    price: null,
    description:
        'La 37e édition des JCC 2026 est présentée sur le site officiel. '
        'Les dates, les séances, les lieux précis et les tarifs ne sont pas '
        'confirmés ici ; consultez la source officielle.',
    colors: [Color(0xFF78AAB9), Color(0xFF497A8F)],
    icon: Icons.movie_creation_rounded,
    attendees: 'Programme et disponibilité à confirmer',
    organizer: 'Centre National du Cinéma et de l’Image',
    imageAsset: 'assets/images/events/jcc_2026.jpg',
    sourceUrl: 'https://jcc.tn/fr',
    festivalId: 'jcc-2026',
    titleTranslations: {
      'fr': 'Journées cinématographiques de Carthage 2026',
      'en': 'Carthage Film Festival 2026',
      'ar': 'أيام قرطاج السينمائية 2026',
    },
    descriptionTranslations: {
      'fr': 'La 37e édition des JCC 2026 est présentée sur le site officiel. Les dates, les séances, les lieux précis et les tarifs ne sont pas confirmés ici ; consultez la source officielle.',
      'en': 'The official website presents the 37th JCC edition in 2026. Dates, screenings, exact venues and prices are not confirmed here; consult the official source.',
      'ar': 'يعرض الموقع الرسمي الدورة السابعة والثلاثين لأيام قرطاج السينمائية لسنة 2026. لم يتم تأكيد التواريخ والعروض والمواقع والأسعار هنا؛ يرجى الرجوع إلى المصدر الرسمي.',
    },
    dateTranslations: {
      'fr': 'Dates à confirmer',
      'en': 'Dates to be confirmed',
      'ar': 'التواريخ قيد التأكيد',
    },
    locationTranslations: {
      'fr': 'Tunis — salles à confirmer',
      'en': 'Tunis — venues to be confirmed',
      'ar': 'تونس — القاعات قيد التأكيد',
    },
  ),
];
