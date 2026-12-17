import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/grade.dart';
import 'models/school_subject.dart';
import 'models/verified_book.dart';
import 'reader/book_reader_screen.dart';
import 'services/book_download_service.dart';

/// لا تضاف أي مادة هنا قبل اعتماد بيانات الطبعة والمصدر وملف PDF.
const approvedBooks=<VerifiedBook>[];

class BooksScreen extends StatefulWidget {
 const BooksScreen({required this.grade,required this.subject,super.key});
 final Grade grade; final SchoolSubject subject;
 @override State<BooksScreen> createState()=>_BooksScreenState();
}
class _BooksScreenState extends State<BooksScreen>{
 final _downloader=BookDownloadService();final Set<String> _favorites={};final Map<String,String> _local={};bool _loading=true;
 List<VerifiedBook> get _books=>approvedBooks.where((b)=>b.isVerified&&b.gradeNumber==widget.grade.number&&b.subjectId==widget.subject.id).toList();
 @override void initState(){super.initState();_load();}
 Future<void> _load()async{final p=await SharedPreferences.getInstance();if(!mounted)return;setState((){_favorites.addAll(p.getStringList('favorite_books')??[]);for(final b in approvedBooks){final path=p.getString('download_${b.id}');if(path!=null)_local[b.id]=path;}_loading=false;});}
 Future<void> _favorite(VerifiedBook b)async{setState((){if(!_favorites.add(b.id))_favorites.remove(b.id);});final p=await SharedPreferences.getInstance();await p.setStringList('favorite_books',_favorites.toList());}
 Future<void> _download(VerifiedBook b)async{try{final f=await _downloader.download(b);final p=await SharedPreferences.getInstance();await p.setString('download_${b.id}',f.path);if(!mounted)return;setState(()=>_local[b.id]=f.path);ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تم تنزيل الكتاب والتحقق من ملف PDF.')));}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('تعذر التنزيل: $e')));}}
 @override Widget build(BuildContext context){
  final c=Theme.of(context).colorScheme;final books=_books;
  return Scaffold(appBar:AppBar(title:Text(widget.subject.name),centerTitle:true),body:_loading?const Center(child:CircularProgressIndicator()):ListView(padding:const EdgeInsets.all(16),children:[
   Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(gradient:LinearGradient(colors:[c.primary,c.primary.withValues(alpha:.82)]),borderRadius:BorderRadius.circular(22)),child:Row(children:[const Icon(Icons.menu_book,size:38,color:Colors.white),const SizedBox(width:14),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(widget.subject.name,style:Theme.of(context).textTheme.titleLarge?.copyWith(color:Colors.white,fontWeight:FontWeight.bold)),Text(widget.grade.displayName,style:const TextStyle(color:Colors.white))]))])),
   const SizedBox(height:20),Row(children:[Expanded(child:Text('كتب المادة',style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.bold))),Text('${books.length} كتاب')]),const SizedBox(height:12),
   if(books.isEmpty)Container(padding:const EdgeInsets.all(22),decoration:BoxDecoration(color:c.surfaceContainerHighest.withValues(alpha:.55),borderRadius:BorderRadius.circular(18)),child:Column(children:[Icon(Icons.menu_book_outlined,size:42,color:c.onSurfaceVariant),const SizedBox(height:10),const Text('لا توجد كتب معتمدة لهذه المادة حالياً',textAlign:TextAlign.center,style:TextStyle(fontWeight:FontWeight.bold)),const SizedBox(height:6),Text('ستظهر الكتب بعد التحقق من الطبعة والمصدر وملف PDF.',textAlign:TextAlign.center,style:TextStyle(color:c.onSurfaceVariant,fontSize:12))]))
   else for(final b in books)Card(margin:const EdgeInsets.only(bottom:12),child:Padding(padding:const EdgeInsets.all(14),child:Column(children:[
    Row(children:[Icon(Icons.picture_as_pdf,color:c.primary,size:38),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(b.title,style:const TextStyle(fontWeight:FontWeight.bold)),Text('طبعة ${b.editionYear} • ${b.formattedSize}'),Text('المصدر: ${b.sourceName}',style:const TextStyle(fontSize:11))])),IconButton(onPressed:()=>_favorite(b),icon:Icon(_favorites.contains(b.id)?Icons.favorite:Icons.favorite_border))]),
    const SizedBox(height:12),Row(children:[Expanded(child:FilledButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>BookReaderScreen(book:b,localPath:_local[b.id]))),icon:const Icon(Icons.menu_book),label:const Text('قراءة الكتاب'))),const SizedBox(width:8),Expanded(child:OutlinedButton.icon(onPressed:_local.containsKey(b.id)?null:()=>_download(b),icon:Icon(_local.containsKey(b.id)?Icons.download_done:Icons.download),label:Text(_local.containsKey(b.id)?'تم التحميل':'تحميل الكتاب')))])
   ])))
  ]));
 }
}
