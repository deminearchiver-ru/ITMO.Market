import 'package:app/prototype/models/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:json_annotation/json_annotation.dart';

void main() {
  group("UtcDateTimeConverter", () {
    const converter = UtcDateTimeConverter();

    test("treats naive ISO-8601 timestamps from SQLite as UTC", () {
      final parsed = converter.fromJson("2026-12-17T12:34:56.789000");

      expect(parsed.isUtc, isTrue);
      expect(parsed, DateTime.utc(2026, 12, 17, 12, 34, 56, 789));
    });

    test("preserves Z-suffixed UTC timestamps", () {
      final parsed = converter.fromJson("2026-12-17T12:00:00Z");

      expect(parsed.isUtc, isTrue);
      expect(parsed, DateTime.utc(2026, 12, 17, 12));
    });

    test("normalizes offset-bearing timestamps to UTC", () {
      final parsed = converter.fromJson("2026-12-17T15:00:00+03:00");

      expect(parsed.isUtc, isTrue);
      expect(parsed, DateTime.utc(2026, 12, 17, 12));
    });

    test("serializes DateTime as UTC ISO-8601", () {
      final value = DateTime.utc(2026, 12, 17, 12);
      expect(converter.toJson(value), "2026-12-17T12:00:00.000Z");
    });
  });

  group("AppCategory", () {
    const json = <String, Object?>{
      "id": "550e8400-e29b-41d4-a716-446655440000",
      "name": "Финансы",
      "slug": "finance",
      "apps_count": 7,
    };

    test("round-trips JSON with snake_case keys", () {
      final category = AppCategory.fromJson(json);

      expect(category.id, "550e8400-e29b-41d4-a716-446655440000");
      expect(category.name, "Финансы");
      expect(category.slug, "finance");
      expect(category.appsCount, 7);
      expect(category.toJson(), json);
    });

    test("supports value equality and copyWith", () {
      final a = AppCategory.fromJson(json);
      final b = AppCategory.fromJson(json);
      final updated = a.copyWith(appsCount: 8);

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(updated.appsCount, 8);
      expect(updated, isNot(a));
    });

    test("throws CheckedFromJsonException on invalid field type", () {
      expect(
        () => AppCategory.fromJson({...json, "apps_count": "not-an-int"}),
        throwsA(isA<CheckedFromJsonException>()),
      );
    });
  });

  group("AppInfo", () {
    const json = <String, Object?>{
      "id": "11111111-1111-4111-8111-111111111111",
      "name": "SuperCalc",
      "description_short": "Fast scientific calculator",
      "description_full": "Full calculator description",
      "age_rating": 12,
      "category_id": "22222222-2222-4222-8222-222222222222",
      "developer": "ITMO",
      "package_name": "ru.itmo.supercalc",
    };

    test("round-trips JSON and formats ageRatingLabel", () {
      final app = AppInfo.fromJson(json);

      expect(app.id, "11111111-1111-4111-8111-111111111111");
      expect(app.name, "SuperCalc");
      expect(app.shortDescription, "Fast scientific calculator");
      expect(app.fullDescription, "Full calculator description");
      expect(app.ageRating, 12);
      expect(app.ageRatingLabel, "12+");
      expect(app.categoryId, "22222222-2222-4222-8222-222222222222");
      expect(app.developer, "ITMO");
      expect(app.packageName, "ru.itmo.supercalc");
      expect(app.toJson(), json);
    });
  });

  group("AppBuild", () {
    test("round-trips JSON and normalizes naive UTC created_at", () {
      final build = AppBuild.fromJson(const {
        "id": "33333333-3333-4333-8333-333333333333",
        "app_id": "11111111-1111-4111-8111-111111111111",
        "version_name": "2.0.0",
        "version_code": 2,
        "architecture": "arm64-v8a",
        "filename": "2.0.0-arm64-v8a.apk",
        "size": 4096,
        "created_at": "2026-12-17T12:00:00",
      });

      expect(build.id, "33333333-3333-4333-8333-333333333333");
      expect(build.appId, "11111111-1111-4111-8111-111111111111");
      expect(build.versionName, "2.0.0");
      expect(build.versionCode, 2);
      expect(build.architecture, "arm64-v8a");
      expect(build.fileName, "2.0.0-arm64-v8a.apk");
      expect(build.sizeInBytes, 4096);
      expect(build.createdAt, DateTime.utc(2026, 12, 17, 12));
      expect(build.toJson()["filename"], "2.0.0-arm64-v8a.apk");
      expect(build.toJson()["size"], 4096);
      expect(build.toJson()["created_at"], "2026-12-17T12:00:00.000Z");
    });
  });

  group("PaginatedList", () {
    const appJson = <String, Object?>{
      "id": "11111111-1111-4111-8111-111111111111",
      "name": "SuperCalc",
      "description_short": "Short",
      "description_full": "Full",
      "age_rating": 0,
      "category_id": "22222222-2222-4222-8222-222222222222",
      "developer": "ITMO",
      "package_name": "ru.itmo.supercalc",
    };

    test("deserializes generic items and computes pagination helpers", () {
      final page = PaginatedList.fromJson(const {
        "items": [appJson],
        "total": 5,
        "limit": 1,
        "offset": 2,
        "end": false,
      }, (item) => AppInfo.fromJson(item! as Map<String, Object?>));

      expect(page.items, hasLength(1));
      expect(page.totalCount, 5);
      expect(page.limit, 1);
      expect(page.offset, 2);
      expect(page.hasReachedEnd, isFalse);
      expect(page.hasMore, isTrue);
      expect(page.nextOffset, 3);
      expect(page.isEmpty, isFalse);
      expect(page.isNotEmpty, isTrue);

      final roundTripped = page.toJson((item) => item.toJson());
      expect(roundTripped["items"], [appJson]);
      expect(roundTripped["total"], 5);
      expect(roundTripped["end"], isFalse);
    });

    test("uses deep equality on items list", () {
      final first = PaginatedList<AppInfo>(
        items: [AppInfo.fromJson(appJson)],
        totalCount: 1,
        limit: 20,
        offset: 0,
        hasReachedEnd: true,
      );
      final second = PaginatedList<AppInfo>(
        items: [AppInfo.fromJson(appJson)],
        totalCount: 1,
        limit: 20,
        offset: 0,
        hasReachedEnd: true,
      );

      expect(first, second);
      expect(first.hashCode, second.hashCode);
    });
  });

  group("HealthStatus", () {
    test("reports isHealthy accurately", () {
      expect(HealthStatus.fromJson(const {"status": "ok"}).isHealthy, isTrue);
      expect(
        HealthStatus.fromJson(const {"status": "degraded"}).isHealthy,
        isFalse,
      );
    });
  });

  group("ApiValidationError", () {
    test(
      "maps wire loc/msg/ctx keys to verbose location/message/context fields",
      () {
        final error = ApiValidationError.fromJson(const {
          "loc": ["body", "items", 0, "name"],
          "msg": "Field required",
          "type": "missing",
          "input": null,
          "ctx": {"min_length": 1},
        });

        expect(error.location, ["body", "items", 0, "name"]);
        expect(error.locationPath, "body.items.0.name");
        expect(error.message, "Field required");
        expect(error.type, "missing");
        expect(error.context, {"min_length": 1});
        expect(error.toJson(), const {
          "loc": ["body", "items", 0, "name"],
          "msg": "Field required",
          "type": "missing",
          "input": null,
          "ctx": {"min_length": 1},
        });
      },
    );
  });
}
