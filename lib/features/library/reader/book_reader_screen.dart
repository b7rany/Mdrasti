import 'dart:io';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import '../models/verified_book.dart';

class BookReaderScreen extends StatefulWidget {
 const BookReaderScreen({required this.book,this.localPath,super.key});
 final VerifiedBook book; final String? localPath;
 @override State<BookReaderScreen> createState()=>_BookReaderScreenState();
}
class _BookReaderScreenState extends State<BookReaderScreen> {
 final _pdf=PdfViewerController(); final _tts=FlutterTts();
 int _page=1,_pages=0; double _speed=.45; bool _speaking=false,_paused=false;
 String get _key=>'book_page_${widget.book.id}';
 @override void initState(){super.initState();_tts.setLanguage('ar');_tts.setSpeechRate(_speed);_tts.setCompletionHandler(() { if (mounted) setState(() => _speaking = false); });_restore();}
 Future<void> _restore() async {final p=await SharedPreferences.getInstance();final n=p.getInt(_key)??1;if(!mounted)return;setState(()=>_page=n);if(n>1)WidgetsBinding.instance.addPostFrameCallback((_) {if(mounted&&_pages>=n)_pdf.jumpToPage(n);});}
 Future<void> _save(int n) async {_page=n;final p=await SharedPreferences.getInstance();await p.setInt(_key,n);}
 Future<void> _speak() async {
  final text=widget.book.narrationText?.trim()??'';
  if(text.isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('لا يوجد نص صوتي معتمد لهذا الكتاب بعد.')));return;}
  if(_speaking&&!_paused){await _tts.pause();setState(()=>_paused=true);return;}
  await _tts.setSpeechRate(_speed);await _tts.speak(text);setState(()=>_speaking=true);
 }
 @override void dispose(){_tts.stop();super.dispose();}
 @override Widget build(BuildContext context){
  final file=widget.localPath==null?null:File(widget.localPath!);final local=file?.existsSync()==true;
  return Scaffold(appBar:AppBar(title:Text(widget.book.title,maxLines:1,overflow:TextOverflow.ellipsis)),
   body:Column(children:[
    Expanded(child:local?SfPdfViewer.file(file!,controller:_pdf,onPageChanged:(d)=>_save(d.newPageNumber),onDocumentLoaded:(d){setState(()=>_pages=d.document.pages.count);_restore();}):SfPdfViewer.network(widget.book.pdfUrl,controller:_pdf,onPageChanged:(d)=>_save(d.newPageNumber),onDocumentLoaded:(d){setState(()=>_pages=d.document.pages.count);_restore();})),
    SafeArea(top:false,child:Padding(padding:const EdgeInsets.all(10),child:Column(children:[
     Row(children:[Text('صفحة $_page من ${_pages==0?'—':_pages}'),const Spacer(),IconButton(onPressed:_page>1?_pdf.previousPage:null,icon:const Icon(Icons.chevron_right)),IconButton(onPressed:_page<_pages?_pdf.nextPage:null,icon:const Icon(Icons.chevron_left))]),
     Row(children:[IconButton(onPressed:_speak,icon:Icon(_speaking&&!_paused?Icons.pause_circle:Icons.play_circle,size:32)),const Text('سرعة الصوت'),Expanded(child:Slider(value:_speed,min:.25,max:.75,divisions:5,onChanged:(v)async{setState(()=>_speed=v);await _tts.setSpeechRate(v);})),IconButton(onPressed:()async{await _tts.stop();setState(()=>_speaking=false);},icon:const Icon(Icons.stop_circle_outlined))]),
     if((widget.book.narrationText??'').isEmpty)const Text('تتوفر القراءة الصوتية عند إرفاق نص مطابق ومعتمد للكتاب.',style:TextStyle(fontSize:11))
    ])))
   ]));
 }
}
