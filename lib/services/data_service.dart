import 'package:dio/dio.dart';
import '../models/song.dart'; import '../models/artist.dart'; import '../core/constants/app_constants.dart';
class DataService {
  final Dio _dio=Dio(BaseOptions(connectTimeout:const Duration(seconds:12),receiveTimeout:const Duration(seconds:20)));
  Future<List<Artist>> fetchIndex(String base) async{
    final r=await _dio.get('$base/${AppConstants.indexFile}');
    final d=r.data; final list=d is List?d:(d is Map? (d['artists']??d['data']??[]) : []);
    return (list as List).map((e)=>Artist.fromJson(Map<String,dynamic>.from(e as Map))).toList();
  }
  Future<List<Song>> fetchArchive(String base,String archive) async{
    final r=await _dio.get('$base/$archive');
    final d=r.data; final list=d is List?d:(d is Map? (d['songs']??d['tracks']??[]) : []);
    return (list as List).map((e)=>Song.fromJson(Map<String,dynamic>.from(e as Map))).toList();
  }
}