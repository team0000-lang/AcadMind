import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'backend.dart';

final ValueNotifier<int> profileScopeRevision = ValueNotifier<int>(0);

class AcadMindData {
  static Future<Map<String, dynamic>> profile() async {
    final id = supabase.auth.currentUser!.id;
    return await supabase
        .from('profiles')
        .select(
            '*, academic_years(name_ar,name_en), groups(name,code), sections(name)')
        .eq('id', id)
        .single();
  }

  static Future<List<Map<String, dynamic>>> subjects() async =>
      List<Map<String, dynamic>>.from(await supabase
          .from('subjects')
          .select('id,name_ar,name_en,description,code,icon_path')
          .eq('is_active', true)
          .isFilter('deleted_at', null)
          .order('display_order'));
  static Future<List<Map<String, dynamic>>> announcements() async =>
      List<Map<String, dynamic>>.from(await supabase
          .from('announcements')
          .select('id,title,content,priority,published_at')
          .eq('is_active', true)
          .isFilter('deleted_at', null)
          .order('published_at', ascending: false)
          .limit(30));
  static Future<List<Map<String, dynamic>>> schedule() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) throw StateError('يجب تسجيل الدخول لعرض الجدول.');
    final cacheKey = 'acadmind_schedule_cache_$userId';

    try {
      final p = await profile();
      var q = supabase
          .from('schedules')
          .select(
              'id,class_type,day_of_week,starts_at,ends_at,location,description,instructor,group_id,section_id,subjects(name_ar,name_en),groups(name,code),sections(name)')
          .eq('is_active', true)
          .isFilter('deleted_at', null);
      if (p['academic_year_id'] != null) {
        q = q.eq('academic_year_id', p['academic_year_id']);
      }
      if (p['group_id'] != null) {
        q = q.or('group_id.is.null,group_id.eq.${p['group_id']}');
      }
      if (p['section_id'] != null) {
        q = q.or('section_id.is.null,section_id.eq.${p['section_id']}');
      }

      final rows = List<Map<String, dynamic>>.from(
          await q.order('day_of_week').order('starts_at'));
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(cacheKey, jsonEncode(rows));
      return rows;
    } catch (error) {
      // Keep the last successfully loaded timetable available during outages.
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString(cacheKey);
      if (cached != null) {
        try {
          final decoded = jsonDecode(cached);
          if (decoded is List) {
            return decoded
                .whereType<Map>()
                .map((row) => Map<String, dynamic>.from(row))
                .toList();
          }
        } catch (_) {
          await prefs.remove(cacheKey);
        }
      }
      rethrow;
    }
  }

  static Future<bool> isOwner() async => (await profile())['role'] == 'owner';
}
