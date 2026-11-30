import 'package:flutter/material.dart';
import 'backend.dart';

class NavigationConfig {
  final String id,title,iconKey,routeKey;
  final int order;
  final bool enabled;
  const NavigationConfig({required this.id,required this.title,required this.iconKey,required this.routeKey,required this.order,required this.enabled});
  factory NavigationConfig.fromMap(Map<String,dynamic> m)=>NavigationConfig(
    id:'${m['id']}',title:'${m['title']}',iconKey:'${m['icon_key']??'home'}',routeKey:'${m['route_key']??'home'}',
    order:int.tryParse('${m['sort_order']??0}')??0,enabled:m['enabled']==true);
}
class AiToolConfig {
  final String id,name,description,iconKey,routeKey,category;
  final int order,homeOrder;
  final bool enabled,showOnHome;
  const AiToolConfig({required this.id,required this.name,required this.description,required this.iconKey,required this.routeKey,required this.category,required this.order,required this.enabled,required this.homeOrder,required this.showOnHome});
  factory AiToolConfig.fromMap(Map<String,dynamic> m)=>AiToolConfig(
    id:'${m['id']}',name:'${m['name']}',description:'${m['description']??''}',iconKey:'${m['icon_key']??'auto_awesome'}',
    routeKey:'${m['route_key']??''}',category:'${m['category']??'Study'}',order:int.tryParse('${m['sort_order']??0}')??0,
    enabled:m['enabled']==true,homeOrder:int.tryParse('${m['home_sort_order']??0}')??0,showOnHome:m['show_on_home']==true);
}
IconData iconFromKey(String key){
  const icons=<String,IconData>{
    'home':Icons.home_rounded,'auto_stories':Icons.auto_stories_rounded,'calendar':Icons.calendar_month_rounded,
    'auto_awesome':Icons.auto_awesome_rounded,'psychology':Icons.psychology_alt_rounded,'account':Icons.account_circle_rounded,
    'picture_as_pdf':Icons.picture_as_pdf_rounded,'summarize':Icons.summarize_rounded,'quiz':Icons.quiz_rounded,
    'style':Icons.style_rounded,'event_note':Icons.event_note_rounded,'lightbulb':Icons.lightbulb_rounded,'analytics':Icons.analytics_rounded};
  return icons[key]??Icons.auto_awesome_rounded;
}
class UiConfigService{
  static Future<List<NavigationConfig>> navigation()async{
    final rows=await supabase.from('app_navigation_items').select().eq('enabled',true).order('sort_order');
    return List<Map<String,dynamic>>.from(rows).map(NavigationConfig.fromMap).toList();
  }
  static Future<List<AiToolConfig>> aiTools({bool homeOnly=false})async{
    var q=supabase.from('ai_tools').select().eq('enabled',true);
    if(homeOnly) q=q.eq('show_on_home',true);
    final rows=await q.order(homeOnly?'home_sort_order':'sort_order');
    return List<Map<String,dynamic>>.from(rows).map(AiToolConfig.fromMap).toList();
  }
  static Future<void> updateNavigation(String id,{String? title,String? iconKey,int? order,bool? enabled})async{
    final p=<String,dynamic>{'updated_at':DateTime.now().toIso8601String()};
    if(title!=null)p['title']=title;if(iconKey!=null)p['icon_key']=iconKey;if(order!=null)p['sort_order']=order;if(enabled!=null)p['enabled']=enabled;
    await supabase.from('app_navigation_items').update(p).eq('id',id);
  }
  static Future<void> updateAiTool(String id,{String? name,String? description,String? iconKey,int? order,bool? enabled,bool? showOnHome,int? homeOrder})async{
    final p=<String,dynamic>{'updated_at':DateTime.now().toIso8601String()};
    if(name!=null)p['name']=name;if(description!=null)p['description']=description;if(iconKey!=null)p['icon_key']=iconKey;
    if(order!=null)p['sort_order']=order;if(enabled!=null)p['enabled']=enabled;if(showOnHome!=null)p['show_on_home']=showOnHome;if(homeOrder!=null)p['home_sort_order']=homeOrder;
    await supabase.from('ai_tools').update(p).eq('id',id);
  }
  static Future<void> addAiTool({required String id,required String name,required String description,required String iconKey,required String routeKey,required String category,required int order})async{
    await supabase.from('ai_tools').insert({'id':id,'name':name,'description':description,'icon_key':iconKey,'route_key':routeKey,'category':category,'sort_order':order,'home_sort_order':order,'enabled':true,'show_on_home':false});
  }
}