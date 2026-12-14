import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/profile.dart';
import '../../models/education_experience.dart';
import '../../models/portfolio_items.dart';
import '../../models/site_data.dart';
import '../../data/portfolio_data.dart';
import '../utils/drive_utils.dart';

class AuthResult {
  final String idToken;
  final String refreshToken;
  final String email;

  const AuthResult({
    required this.idToken,
    required this.refreshToken,
    required this.email,
  });
}

class SaveResult {
  final bool success;
  final String? errorMessage;
  final int statusCode;
  final String? refreshedToken;

  const SaveResult({
    required this.success,
    this.errorMessage,
    this.statusCode = 200,
    this.refreshedToken,
  });
}

class FirebaseService {
  static const String apiKey = 'AIzaSyC4JMX3TvMpBdZ1I3-tIV9ETbDIQ4PHaKY';
  static const String projectId = 'imilham-portfolio';
  static const String collection = 'portfolio';
  static const String docId = 'main';

  static const String firestoreEndpoint =
      'https://firestore.googleapis.com/v1/projects/$projectId/databases/(default)/documents/$collection/$docId?key=$apiKey';

  static const String inquiriesCollectionEndpoint =
      'https://firestore.googleapis.com/v1/projects/$projectId/databases/(default)/documents/inquiries?key=$apiKey';

  static const String authEndpoint =
      'https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=$apiKey';

  static const String tokenEndpoint =
      'https://securetoken.googleapis.com/v1/token?key=$apiKey';

  /// Sign in with Firebase email and password via Firebase Auth REST API.
  /// Returns AuthResult (idToken, refreshToken, email) on success, or throws on error.
  static Future<AuthResult> signInWithEmailAndPassword(
      String email, String password) async {
    final response = await http.post(
      Uri.parse(authEndpoint),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email.trim(),
        'password': password,
        'returnSecureToken': true,
      }),
    );

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode == 200 && data.containsKey('idToken')) {
      return AuthResult(
        idToken: data['idToken'] as String,
        refreshToken: data['refreshToken'] as String? ?? '',
        email: data['email'] as String? ?? email.trim(),
      );
    } else {
      final errorMap = data['error'] as Map<String, dynamic>?;
      final message = errorMap?['message']?.toString() ?? 'Invalid credentials';
      throw Exception(message);
    }
  }

  /// Exchange a Firebase refresh token for a fresh idToken.
  static Future<String?> refreshIdToken(String refreshToken) async {
    try {
      final response = await http.post(
        Uri.parse(tokenEndpoint),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: 'grant_type=refresh_token&refresh_token=$refreshToken',
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return data['id_token'] as String?;
      }
    } catch (_) {}
    return null;
  }

  /// Fetch the latest site data from Firestore.
  static Future<SiteData> fetchSiteData() async {
    try {
      final response = await http
          .get(Uri.parse(firestoreEndpoint))
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final Map<String, dynamic> json = jsonDecode(response.body);
        final fields = json['fields'] as Map<String, dynamic>?;

        if (fields != null) {
          return _parseSiteDataFromFirestore(fields);
        }
      }
    } catch (_) {
      // In case of network timeout or offline mode, fall back safely
      // to the pre-seeded defaultSiteData
    }
    return defaultSiteData;
  }

  /// Save full SiteData to Firestore via REST PATCH with automatic token refresh.
  static Future<SaveResult> saveSiteData(
    SiteData data, {
    String? idToken,
    String? refreshToken,
  }) async {
    final fieldsMap = <String, dynamic>{
      'profile': _toFirestoreValue(data.profile.toJson()),
      'education': _toFirestoreValue(data.education.map((e) => e.toJson()).toList()),
      'experience': _toFirestoreValue(data.experience.map((e) => e.toJson()).toList()),
      'projects': _toFirestoreValue(data.projects.map((p) => p.toJson()).toList()),
      'gallery': _toFirestoreValue(data.gallery.map((g) => g.toJson()).toList()),
      'blog': _toFirestoreValue(data.blog.map((b) => b.toJson()).toList()),
    };

    final patchUrl =
        '$firestoreEndpoint&updateMask.fieldPaths=profile&updateMask.fieldPaths=education&updateMask.fieldPaths=experience&updateMask.fieldPaths=projects&updateMask.fieldPaths=gallery&updateMask.fieldPaths=blog';

    final authRes = await _sendWithTokenRefresh(
      (token) {
        final headers = <String, String>{'Content-Type': 'application/json'};
        if (token != null && token.isNotEmpty) {
          headers['Authorization'] = 'Bearer $token';
        }
        return http.patch(
          Uri.parse(patchUrl),
          headers: headers,
          body: jsonEncode({'fields': fieldsMap}),
        );
      },
      idToken: idToken,
      refreshToken: refreshToken,
    );

    final response = authRes.response;
    final newlyRefreshedToken = authRes.refreshedToken;

    if (response.statusCode == 200) {
      return SaveResult(
        success: true,
        refreshedToken: newlyRefreshedToken,
      );
    }

    String errorMsg = 'Failed to save (Status ${response.statusCode})';
    try {
      final Map<String, dynamic> bodyJson = jsonDecode(response.body);
      final errorMap = bodyJson['error'] as Map<String, dynamic>?;
      if (errorMap != null && errorMap.containsKey('message')) {
        errorMsg = errorMap['message'].toString();
      }
    } catch (_) {}

    if (response.statusCode == 401 || response.statusCode == 403) {
      errorMsg = 'Session expired or insufficient permissions. Please log in again.';
    }

    return SaveResult(
      success: false,
      errorMessage: errorMsg,
      statusCode: response.statusCode,
      refreshedToken: newlyRefreshedToken,
    );
  }

  static dynamic _toFirestoreValue(dynamic val) {
    if (val == null) {
      return {'nullValue': null};
    }
    if (val is bool) {
      return {'booleanValue': val};
    }
    if (val is int) {
      return {'integerValue': val.toString()};
    }
    if (val is double) {
      return {'doubleValue': val};
    }
    if (val is String) {
      return {'stringValue': val};
    }
    if (val is List) {
      if (val.isEmpty) {
        return {'arrayValue': {}};
      }
      return {
        'arrayValue': {
          'values': val.map(_toFirestoreValue).toList(),
        }
      };
    }
    if (val is Map) {
      final fields = <String, dynamic>{};
      for (final entry in val.entries) {
        fields[entry.key.toString()] = _toFirestoreValue(entry.value);
      }
      return {
        'mapValue': {'fields': fields}
      };
    }
    return {'stringValue': val.toString()};
  }

  static dynamic _extractValue(dynamic val) {
    if (val is! Map<String, dynamic>) return null;
    if (val.containsKey('stringValue')) return val['stringValue'];
    if (val.containsKey('booleanValue')) return val['booleanValue'];
    if (val.containsKey('integerValue')) {
      return int.tryParse(val['integerValue'].toString()) ?? 0;
    }
    if (val.containsKey('doubleValue')) {
      return (val['doubleValue'] as num?)?.toDouble() ?? 0.0;
    }
    if (val.containsKey('arrayValue')) {
      final values = val['arrayValue']['values'] as List<dynamic>? ?? [];
      return values.map(_extractValue).toList();
    }
    if (val.containsKey('mapValue')) {
      final mapFields = val['mapValue']['fields'] as Map<String, dynamic>? ?? {};
      final res = <String, dynamic>{};
      for (final entry in mapFields.entries) {
        res[entry.key] = _extractValue(entry.value);
      }
      return res;
    }
    return null;
  }

  static SiteData _parseSiteDataFromFirestore(Map<String, dynamic> fields) {
    // 1. Profile
    final profileMap = _extractValue(fields['profile']) as Map<String, dynamic>? ?? {};

    final rawHeroPhoto = profileMap['heroPhoto']?.toString() ?? '';
    final resolvedHeroPhoto = getDriveViewUrl(rawHeroPhoto);

    final rawCvUrl = profileMap['cvUrl']?.toString() ?? '';
    final resolvedCvUrl = getDriveDownloadUrl(rawCvUrl);

    final statsList = (profileMap['stats'] as List<dynamic>? ?? [])
        .map((s) => StatItem(
              label: s['label']?.toString() ?? '',
              value: s['value']?.toString() ?? '',
            ))
        .toList();

    final rawCarousel = (profileMap['carouselTexts'] as List<dynamic>? ?? [])
        .map((t) => t.toString().trim())
        .where((t) => t.isNotEmpty)
        .toList();
    final carouselTexts = (rawCarousel.length >= 2 &&
            !rawCarousel.contains('a Mobile Engineer'))
        ? rawCarousel
        : defaultSiteData.profile.carouselTexts;

    final rawName = profileMap['name']?.toString() ?? '';
    final resolvedName = (rawName.isEmpty || rawName == 'Ilham')
        ? defaultSiteData.profile.name
        : rawName;

    final skills = (profileMap['skills'] as List<dynamic>? ?? [])
        .map((s) => s.toString())
        .toList();

    final certifications = (profileMap['certifications'] as List<dynamic>? ?? [])
        .map((c) => c.toString())
        .toList();

    final rawEmail = profileMap['email']?.toString().trim() ?? '';
    final resolvedEmail =
        rawEmail.isNotEmpty ? rawEmail : defaultSiteData.profile.email;

    final profile = Profile(
      name: resolvedName,
      tagline: profileMap['tagline']?.toString() ?? defaultSiteData.profile.tagline,
      bio: profileMap['bio']?.toString() ?? defaultSiteData.profile.bio,
      location: profileMap['location']?.toString() ?? defaultSiteData.profile.location,
      email: resolvedEmail,
      github: profileMap['github']?.toString() ?? defaultSiteData.profile.github,
      linkedin: profileMap['linkedin']?.toString() ?? defaultSiteData.profile.linkedin,
      twitter: profileMap['twitter']?.toString() ?? defaultSiteData.profile.twitter,
      whatsapp: profileMap['whatsapp']?.toString() ?? defaultSiteData.profile.whatsapp,
      heroSummary: (profileMap['heroSummary']?.toString().trim().isNotEmpty ?? false)
          ? profileMap['heroSummary'].toString()
          : defaultSiteData.profile.heroSummary,
      turnstileSiteKey: profileMap['turnstileSiteKey']?.toString() ?? '',
      contactWebhookUrl: profileMap['contactWebhookUrl']?.toString() ?? '',
      heroPhoto: resolvedHeroPhoto.isNotEmpty ? resolvedHeroPhoto : rawHeroPhoto,
      siteTitle: profileMap['siteTitle']?.toString() ?? defaultSiteData.profile.siteTitle,
      cvUrl: resolvedCvUrl.isNotEmpty ? resolvedCvUrl : rawCvUrl,
      enableCarousel: profileMap['enableCarousel'] as bool? ?? true,
      carouselTexts: carouselTexts.isNotEmpty
          ? carouselTexts
          : defaultSiteData.profile.carouselTexts,
      skills: skills,
      certifications: certifications,
      stats: statsList.isNotEmpty ? statsList : defaultSiteData.profile.stats,
    );

    // 2. Education - loaded directly from Firebase
    final rawEducation = _extractValue(fields['education']) as List<dynamic>? ?? [];
    final education = rawEducation
        .map((e) => Education.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    // 3. Experience - loaded directly from Firebase
    final rawExperience = _extractValue(fields['experience']) as List<dynamic>? ?? [];
    final experience = rawExperience
        .map((e) => Experience.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    // 4. Projects - loaded directly from Firebase
    final rawProjects = _extractValue(fields['projects']) as List<dynamic>? ?? [];
    final projects = rawProjects
        .map((p) => Project.fromJson(Map<String, dynamic>.from(p as Map)))
        .toList();

    // 5. Gallery - loaded directly from Firebase with zero dummy fallback
    final rawGallery = _extractValue(fields['gallery']) as List<dynamic>? ?? [];
    final gallery = rawGallery
        .map((g) => GalleryPhoto.fromJson(Map<String, dynamic>.from(g as Map)))
        .toList();

    // 6. Blog
    final rawBlog = _extractValue(fields['blog']) as List<dynamic>? ?? [];
    final blog = rawBlog.isNotEmpty
        ? rawBlog
            .map((b) => BlogPost.fromJson(Map<String, dynamic>.from(b as Map)))
            .toList()
        : defaultSiteData.blog;

    return SiteData(
      profile: profile,
      education: education,
      experience: experience,
      projects: projects,
      gallery: gallery,
      blog: blog,
    );
  }

  static Future<({http.Response response, String? refreshedToken})>
      _sendWithTokenRefresh(
    Future<http.Response> Function(String? token) request, {
    String? idToken,
    String? refreshToken,
  }) async {
    String? newlyRefreshedToken;
    var response = await request(idToken);
    if ((response.statusCode == 401 || response.statusCode == 403) &&
        refreshToken != null &&
        refreshToken.isNotEmpty) {
      final fresh = await refreshIdToken(refreshToken);
      if (fresh != null && fresh.isNotEmpty) {
        newlyRefreshedToken = fresh;
        response = await request(fresh);
      }
    }
    return (response: response, refreshedToken: newlyRefreshedToken);
  }

  /// Submits a public contact inquiry to an optional webhook (Cloudflare Worker /
  /// Formspree / Web3Forms) and/or Firestore `inquiries` collection.
  static Future<({bool success, bool needsMailFallback, String? errorMessage})>
      submitContactInquiry({
    required ContactInquiry inquiry,
    String? contactWebhookUrl,
    String? turnstileToken,
  }) async {
    bool webhookOk = false;
    bool firestoreOk = false;

    final webhook = (contactWebhookUrl ?? '').trim();
    if (webhook.isNotEmpty) {
      try {
        final res = await http
            .post(
              Uri.parse(webhook),
              headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json',
              },
              body: jsonEncode({
                ...inquiry.toJson(),
                if (turnstileToken != null && turnstileToken.isNotEmpty)
                  'cf-turnstile-response': turnstileToken,
              }),
            )
            .timeout(const Duration(seconds: 10));
        webhookOk = res.statusCode >= 200 && res.statusCode < 300;
      } catch (_) {}
    }

    try {
      final fields = <String, dynamic>{};
      for (final entry in inquiry.toJson().entries) {
        fields[entry.key] = _toFirestoreValue(entry.value);
      }
      final res = await http
          .post(
            Uri.parse(inquiriesCollectionEndpoint),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'fields': fields}),
          )
          .timeout(const Duration(seconds: 10));
      firestoreOk = res.statusCode >= 200 && res.statusCode < 300;
    } catch (_) {}

    if (webhookOk || firestoreOk) {
      return (success: true, needsMailFallback: false, errorMessage: null);
    }

    return (
      success: false,
      needsMailFallback: true,
      errorMessage:
          'Direct form endpoint is not yet enabled on Firestore/Webhook. You can send via your email app below.',
    );
  }

  /// Fetch contact inquiries from Firestore (authenticated Admin only).
  static Future<({List<ContactInquiry> items, String? refreshedToken, int statusCode})>
      fetchInquiries({
    required String idToken,
    String? refreshToken,
  }) async {
    final res = await _sendWithTokenRefresh(
      (token) => http
          .get(
            Uri.parse('$inquiriesCollectionEndpoint&pageSize=100'),
            headers: {
              if (token != null && token.isNotEmpty)
                'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 8)),
      idToken: idToken,
      refreshToken: refreshToken,
    );

    if (res.response.statusCode != 200) {
      return (
        items: <ContactInquiry>[],
        refreshedToken: res.refreshedToken,
        statusCode: res.response.statusCode,
      );
    }

    final decoded = jsonDecode(res.response.body) as Map<String, dynamic>;
    final docs = decoded['documents'] as List<dynamic>? ?? [];
    final inquiries = <ContactInquiry>[];
    for (final doc in docs) {
      if (doc is! Map<String, dynamic>) continue;
      final fields = doc['fields'] as Map<String, dynamic>? ?? {};
      final map = <String, dynamic>{};
      for (final entry in fields.entries) {
        map[entry.key] = _extractValue(entry.value);
      }
      final docPath = doc['name']?.toString() ?? '';
      inquiries.add(ContactInquiry.fromJson(map, docPath: docPath));
    }
    inquiries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return (
      items: inquiries,
      refreshedToken: res.refreshedToken,
      statusCode: 200,
    );
  }

  static Future<bool> deleteInquiry({
    required String docPath,
    required String idToken,
    String? refreshToken,
  }) async {
    if (docPath.isEmpty) return false;
    final url = 'https://firestore.googleapis.com/v1/$docPath?key=$apiKey';
    final res = await _sendWithTokenRefresh(
      (token) => http.delete(
        Uri.parse(url),
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
      idToken: idToken,
      refreshToken: refreshToken,
    );
    return res.response.statusCode == 200;
  }
}
