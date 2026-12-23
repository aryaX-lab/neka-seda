class FaNum {
  static const _l=['0','1','2','3','4','5','6','7','8','9'];
  static const _p=['۰','۱','۲','۳','۴','۵','۶','۷','۸','۹'];
  static String fa(String s){for(var i=0;i<10;i++){s=s.replaceAll(_l[i],_p[i]);}return s;}
  static String duration(Duration d){if(d.isNegative)d=Duration.zero;final h=d.inHours,m=d.inMinutes.remainder(60),s=d.inSeconds.remainder(60);String pad(int n)=>n.toString().padLeft(2,'0');return fa(h>0?'$h:${pad(m)}:${pad(s)}':'$m:${pad(s)}');}
  static String count(int n)=>fa('$n');
  static String percent(int p)=>'${fa('$p')}٪';
}
const Map<String,String> kGenreFa={'shotti':'شوتی','takdast':'تک‌دست','hamasi':'حماسی','jaddei':'جاده‌ای','remix':'ریمیکس','aramesh':'آرامش','darya':'دریا','jangal':'جنگل'};
String genreFa(String g)=>kGenreFa[g]??g;