import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';

const vino = Color(0xFF5B0015);
const azul = Color(0xFF80AEE8);
const marfil = Color(0xFFF7F2E0);
String dinero(num n) => '\$${n.toStringAsFixed(2)}';
void main() => runApp(const Cafetese());

class Producto {
  final String nombre, categoria, descripcion;
  final int precio, stock;
  final IconData icono;
  const Producto(this.nombre, this.categoria, this.descripcion, this.precio, this.stock, this.icono);
}
const menu = [
  Producto('Torta de huevo','Desayunos','Torta preparada con huevo.',32,12,Icons.breakfast_dining),
  Producto('Chilaquiles verdes','Comidas','Chilaquiles con salsa verde.',48,8,Icons.restaurant),
  Producto('Agua de jamaica','Bebidas','Agua fresca de jamaica.',18,20,Icons.local_drink),
  Producto('Café americano','Bebidas','Café caliente recién preparado.',22,18,Icons.coffee),
  Producto('Muffin','Postres','Pan dulce individual.',30,12,Icons.cake),
];
class Pedido {
  final Map<Producto,int> items;
  final DateTime fecha = DateTime.now();
  Pedido(Map<Producto,int> origen): items = Map.unmodifiable(origen);
  int get total => items.entries.fold(0,(s,e)=>s+e.key.precio*e.value);
}
class Cafetese extends StatelessWidget {
  const Cafetese({super.key});
  @override Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner:false, title:'APP CAFETESE',
    theme:ThemeData(useMaterial3:true, colorScheme:ColorScheme.fromSeed(seedColor:vino,primary:vino,secondary:azul,surface:marfil),scaffoldBackgroundColor:marfil,
      appBarTheme:const AppBarTheme(backgroundColor:marfil,foregroundColor:vino),
      filledButtonTheme:FilledButtonThemeData(style:FilledButton.styleFrom(backgroundColor:vino,foregroundColor:marfil,padding:const EdgeInsets.all(16)))),
    home:const Inicio());
}
class Inicio extends StatefulWidget {
  const Inicio({super.key});
  @override State<Inicio> createState()=>_InicioState();
}
class _InicioState extends State<Inicio> {
  final form=GlobalKey<FormState>();
  final correo=TextEditingController(), clave=TextEditingController(), nombre=TextEditingController();
  bool registro=false, ocultar=true;
  @override void dispose(){correo.dispose();clave.dispose();nombre.dispose();super.dispose();}
  void entrar(){if(!form.currentState!.validate())return; Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>Catalogo(nombre:registro?nombre.text.trim():correo.text.trim().split('@').first)));}
  InputDecoration campo(String texto,IconData icono)=>InputDecoration(labelText:texto,prefixIcon:Icon(icono,color:vino),filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(18),borderSide:BorderSide.none));
  @override Widget build(BuildContext context)=>Scaffold(body:SafeArea(child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:480),child:SingleChildScrollView(padding:const EdgeInsets.all(24),child:Form(key:form,child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    const CircleAvatar(radius:38,backgroundColor:azul,child:Icon(Icons.coffee,size:44,color:vino)),
    const SizedBox(height:12),const Text('CAFETESE',textAlign:TextAlign.center,style:TextStyle(fontFamily:'Georgia',fontSize:38,fontWeight:FontWeight.bold,color:vino)),
    const Text('TU CAFETERÍA UNIVERSITARIA',textAlign:TextAlign.center,style:TextStyle(color:vino,letterSpacing:1.5,fontSize:11)),
    const SizedBox(height:24),const BannerInfo(titulo:'Tu momento favorito',texto:'Pide, recoge y disfruta entre clases.',icono:Icons.coffee),
    const SizedBox(height:20),Titulo(registro?'Crea tu cuenta':'¡Bienvenido!'),
    const Text('Acceso de demostración. No uses tu contraseña real.'),const SizedBox(height:16),
    if(registro)...[TextFormField(controller:nombre,decoration:campo('Nombre',Icons.person_outline),validator:(v)=>v==null||v.trim().isEmpty?'Escribe tu nombre':null),const SizedBox(height:12)],
    TextFormField(controller:correo,keyboardType:TextInputType.emailAddress,decoration:campo('Correo electrónico',Icons.mail_outline),validator:(v)=>v==null||!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())?'Escribe un correo válido':null),const SizedBox(height:12),
    TextFormField(controller:clave,obscureText:ocultar,decoration:campo('Contraseña de prueba',Icons.lock_outline).copyWith(suffixIcon:IconButton(onPressed:()=>setState(()=>ocultar=!ocultar),icon:Icon(ocultar?Icons.visibility_outlined:Icons.visibility_off_outlined))),validator:(v)=>v==null||v.length<6?'Usa al menos 6 caracteres':null),
    const SizedBox(height:20),FilledButton(onPressed:entrar,child:Text(registro?'Registrarme (demo)':'Iniciar sesión')),
    TextButton(onPressed:()=>setState(()=>registro=!registro),child:Text(registro?'Ya tengo cuenta':'¿No tienes cuenta? Regístrate')),
    const Text('Prototipo local · sin autenticación real',textAlign:TextAlign.center,style:TextStyle(fontSize:12)),
  ])))))));
}
class Catalogo extends StatefulWidget {
  final String nombre;
  const Catalogo({super.key,this.nombre="alumno"});
  @override State<Catalogo> createState()=>_CatalogoState();
}
class _CatalogoState extends State<Catalogo> {
  final carrito=<Producto,int>{}; final historial=<Pedido>[];
  String filtro='Todos', busqueda=''; bool sonido=true;
  int stockRestante(Producto p)=>p.stock-historial.fold<int>(0,(s,o)=>s+(o.items[p]??0));
  int get cantidad=>carrito.values.fold(0,(a,b)=>a+b);
  int get total=>carrito.entries.fold(0,(a,e)=>a+e.key.precio*e.value);
  final AudioPlayer _audio = AudioPlayer();
  Uint8List generarTono(double frecuencia) {
    const tasa = 22050;
    const muestras = 3307;
    final b = ByteData(44 + muestras * 2);
    void texto(int pos, String s) {
      for (var i = 0; i < s.length; i++) {
        b.setUint8(pos + i, s.codeUnitAt(i));
      }
    }
    texto(0, 'RIFF');
    b.setUint32(4, b.lengthInBytes - 8, Endian.little);
    texto(8, 'WAVE');
    texto(12, 'fmt ');
    b.setUint32(16, 16, Endian.little);
    b.setUint16(20, 1, Endian.little);
    b.setUint16(22, 1, Endian.little);
    b.setUint32(24, tasa, Endian.little);
    b.setUint32(28, tasa * 2, Endian.little);
    b.setUint16(32, 2, Endian.little);
    b.setUint16(34, 16, Endian.little);
    texto(36, 'data');
    b.setUint32(40, muestras * 2, Endian.little);
    for (var i = 0; i < muestras; i++) {
      final envolvente = math.min(1.0, i / 150) * (1 - i / muestras);
      b.setInt16(44 + i * 2,
          (6500 * envolvente * math.sin(2 * math.pi * frecuencia * i / tasa)).round(),
          Endian.little);
    }
    return b.buffer.asUint8List();
  }

  Future<void> tono([double frecuencia = 850]) async {
    if (!sonido || !mounted) return;
    try {
      await _audio.stop();
      if (!mounted || !sonido) return;
      await _audio.play(BytesSource(generarTono(frecuencia), mimeType: 'audio/wav'));
    } catch (e) {
      debugPrint('Audio CAFETESE: $e');
    }
  }
  @override void dispose() { _audio.dispose(); super.dispose(); }
  void alternarSonido() {
    setState(() => sonido = !sonido);
    if (sonido) { tono(1000); } else { _audio.stop(); }
  }
  void cambiar(Producto p,int n){if(n<0||n>stockRestante(p))return;setState((){if(n==0){carrito.remove(p);}else{carrito[p]=n;}});tono(n == 0 ? 420 : 850);}
  void registrar(Pedido pedido){setState((){historial.add(pedido);carrito.clear();});}
  void abrirCarrito()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>Carrito(estado:this)));
  @override Widget build(BuildContext context){
    final visibles=menu.where((p)=>(filtro=='Todos'||p.categoria==filtro)&&p.nombre.toLowerCase().contains(busqueda.toLowerCase())).toList();
    return Scaffold(appBar:AppBar(title:const Text('CAFETESE',style:TextStyle(fontFamily:'Georgia',fontWeight:FontWeight.bold)),actions:[IconButton(tooltip:'Cerrar sesión',onPressed:()=>Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>const Inicio())),icon:const Icon(Icons.logout)),IconButton(tooltip: sonido ? 'Desactivar sonido' : 'Activar sonido',onPressed:alternarSonido,icon:Icon(sonido?Icons.volume_up:Icons.volume_off)),IconButton(onPressed:abrirCarrito,icon:Badge(label:Text('$cantidad'),child:const Icon(Icons.shopping_bag_outlined)))]),
      body:ListView(padding:const EdgeInsets.all(16),children:[
        Titulo('Hola, ${widget.nombre}'),const Text('¿Qué se te antoja hoy?'),const SizedBox(height:12),const BannerInfo(titulo:'Buen café, buenos momentos',texto:'Pide con anticipación y recoge en cafetería.',icono:Icons.coffee),const SizedBox(height:16),
        TextField(onChanged:(v)=>setState(()=>busqueda=v),decoration:InputDecoration(hintText:'Buscar en el menú',prefixIcon:const Icon(Icons.search),filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(16),borderSide:BorderSide.none))),
        const SizedBox(height:12),SingleChildScrollView(scrollDirection:Axis.horizontal,child:Row(children:['Todos','Desayunos','Comidas','Bebidas','Postres'].map((c)=>Padding(padding:const EdgeInsets.only(right:6),child:ChoiceChip(avatar:Icon({'Todos':Icons.restaurant_menu,'Desayunos':Icons.breakfast_dining,'Comidas':Icons.restaurant,'Bebidas':Icons.local_cafe,'Postres':Icons.cake}[c],color:filtro==c?marfil:vino),selectedColor:vino,labelStyle:TextStyle(color:filtro==c?marfil:vino),label:Text(c),selected:filtro==c,onSelected:(_)=>setState(()=>filtro=c)))).toList())),
        const SizedBox(height:16),const Titulo('Menú disponible'),
        if(visibles.isEmpty) const Padding(padding:EdgeInsets.all(24),child:Text('No se encontraron productos.')),
        GridView.builder(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),gridDelegate:const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent:240,mainAxisExtent:220,crossAxisSpacing:12,mainAxisSpacing:12),itemCount:visibles.length,itemBuilder:(_,i){final p=visibles[i];return Card(color:Colors.white,clipBehavior:Clip.antiAlias,child:InkWell(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>Detalle(p:p,estado:this))),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[Expanded(child:ColoredBox(color:azul.withAlpha(95),child:Icon(p.icono,size:48,color:vino))),Padding(padding:const EdgeInsets.all(10),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('${stockRestante(p)-(carrito[p]??0)} disponibles',style:const TextStyle(fontSize:12)),Text(p.nombre,maxLines:1,overflow:TextOverflow.ellipsis),Row(children:[Expanded(child:Text(dinero(p.precio),style:const TextStyle(color:vino,fontWeight:FontWeight.bold,fontSize:18))),IconButton.filled(onPressed:(carrito[p]??0)<stockRestante(p)?()=>cambiar(p,(carrito[p]??0)+1):null,icon:const Icon(Icons.add))])]))])));})]),
      bottomNavigationBar:NavigationBar(selectedIndex:0,onDestinationSelected:(i){if(i==1)abrirCarrito();if(i==2)Navigator.push(context,MaterialPageRoute(builder:(_)=>Historial(pedidos:historial)));},destinations:const [NavigationDestination(icon:Icon(Icons.restaurant_menu),label:'Menú'),NavigationDestination(icon:Icon(Icons.shopping_bag_outlined),label:'Carrito'),NavigationDestination(icon:Icon(Icons.receipt_long),label:'Pedidos')]));
  }
}
class Titulo extends StatelessWidget {final String texto;const Titulo(this.texto,{super.key});@override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.symmetric(vertical:8),child:Text(texto,style:const TextStyle(color:vino,fontSize:21,fontWeight:FontWeight.bold)));}
class BannerInfo extends StatelessWidget {final String titulo,texto;final IconData icono;const BannerInfo({super.key,required this.titulo,required this.texto,required this.icono});@override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:vino,borderRadius:BorderRadius.circular(18)),child:Row(children:[CircleAvatar(backgroundColor:azul,child:Icon(icono,color:vino)),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(titulo,style:const TextStyle(color:marfil,fontWeight:FontWeight.bold,fontSize:18)),Text(texto,style:const TextStyle(color:marfil))]))]));}
class Detalle extends StatefulWidget {final Producto p;final _CatalogoState estado;const Detalle({super.key,required this.p,required this.estado});@override State<Detalle> createState()=>_DetalleState();}
class _DetalleState extends State<Detalle>{int n=1;@override Widget build(BuildContext context){final p=widget.p;final disponibles=widget.estado.stockRestante(p)-(widget.estado.carrito[p]??0);return Scaffold(appBar:AppBar(title:const Text('Detalle del producto')),body:ListView(padding:const EdgeInsets.all(20),children:[Container(height:180,decoration:BoxDecoration(color:azul,borderRadius:BorderRadius.circular(20)),child:Icon(p.icono,size:90,color:vino)),Titulo(p.nombre),Text(p.descripcion),Titulo(dinero(p.precio)),Text('$disponibles disponibles'),Row(mainAxisAlignment:MainAxisAlignment.center,children:[IconButton(onPressed:n>1?()=>setState(()=>n--):null,icon:const Icon(Icons.remove_circle_outline)),AnimatedSwitcher(duration:const Duration(milliseconds:180),child:Text('$n',key:ValueKey(n),style:const TextStyle(fontSize:24))),IconButton(onPressed:n<disponibles?()=>setState(()=>n++):null,icon:const Icon(Icons.add_circle_outline))]),FilledButton(onPressed:n<=disponibles?(){widget.estado.cambiar(p,(widget.estado.carrito[p]??0)+n);Navigator.pop(context);}:null,child:Text('Agregar al carrito · ${dinero(p.precio*n)}'))]));}}
class Carrito extends StatefulWidget {final _CatalogoState estado;const Carrito({super.key,required this.estado});@override State<Carrito> createState()=>_CarritoState();}
class _CarritoState extends State<Carrito>{@override Widget build(BuildContext context){final e=widget.estado;return Scaffold(appBar:AppBar(title:const Text('Mi carrito')),body:e.carrito.isEmpty?const Center(child:Text('Tu carrito está vacío')):ListView(padding:const EdgeInsets.all(16),children:[for(final item in e.carrito.entries)Card(color:Colors.white,child:Padding(padding:const EdgeInsets.all(12),child:Column(children:[ListTile(leading:Icon(item.key.icono,color:vino),title:Text(item.key.nombre),subtitle:Text(dinero(item.key.precio)),trailing:IconButton(onPressed:()=>setState(()=>e.cambiar(item.key,0)),icon:const Icon(Icons.delete_outline))),Row(children:[IconButton(onPressed:()=>setState(()=>e.cambiar(item.key,item.value-1)),icon:const Icon(Icons.remove)),AnimatedSwitcher(duration:const Duration(milliseconds:180),child:Text('${item.value}',key:ValueKey(item.value))),IconButton(onPressed:item.value<e.stockRestante(item.key)?()=>setState(()=>e.cambiar(item.key,item.value+1)):null,icon:const Icon(Icons.add)),const Spacer(),Text(dinero(item.key.precio*item.value),style:const TextStyle(fontWeight:FontWeight.bold,color:vino))])]))),const SizedBox(height:12),Titulo('Total: ${dinero(e.total)}'),FilledButton(onPressed:()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>Confirmacion(estado:e)));if(mounted)setState((){});},child:const Text('Continuar al pedido'))]));}}
class Confirmacion extends StatefulWidget {final _CatalogoState estado;const Confirmacion({super.key,required this.estado});@override State<Confirmacion> createState()=>_ConfirmacionState();}
class _ConfirmacionState extends State<Confirmacion>{bool confirmado=false;@override Widget build(BuildContext context){final e=widget.estado;return Scaffold(appBar:AppBar(title:const Text('Confirmar pedido')),body:ListView(padding:const EdgeInsets.all(16),children:[const BannerInfo(titulo:'¡Casi está listo!',texto:'Revisa tu pedido antes de confirmar.',icono:Icons.fact_check_outlined),const Titulo('Resumen de tu pedido'),Card(color:Colors.white,child:Column(children:[for(final item in e.carrito.entries)ListTile(leading:CircleAvatar(backgroundColor:azul,child:Icon(item.key.icono,color:vino)),title:Text(item.key.nombre),subtitle:Text('${item.value} × ${dinero(item.key.precio)}'),trailing:Text(dinero(item.key.precio*item.value)))])),const Titulo('Información de entrega'),const Card(color:Colors.white,child:Column(children:[ListTile(leading:Icon(Icons.place_outlined,color:vino),title:Text('Recoger en cafetería'),subtitle:Text('Entrega presencial')),ListTile(leading:Icon(Icons.schedule,color:vino),title:Text('Tiempo estimado'),subtitle:Text('20 minutos (ejemplo)'))])),Card(color:Colors.white,child:ListTile(title:Text('Total · ${e.cantidad} artículos'),trailing:Text(dinero(e.total),style:const TextStyle(fontSize:22,fontWeight:FontWeight.bold,color:vino)))),const Padding(padding:EdgeInsets.all(12),child:Text('Modo de prueba: no se enviará ningún pedido a Firebase.')),FilledButton(onPressed:confirmado||e.carrito.isEmpty?null:(){setState(()=>confirmado=true);final pedido=Pedido(e.carrito);e.registrar(pedido);e.tono(1250);Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>Exito(pedido:pedido)));},child:const Text('Confirmar pedido de prueba')),TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Volver al carrito'))]));}}
class Exito extends StatelessWidget {final Pedido pedido;const Exito({super.key,required this.pedido});@override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Pedido confirmado')),body:Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[TweenAnimationBuilder<double>(tween:Tween(begin:0,end:1),duration:const Duration(milliseconds:500),builder:(_,v,child)=>Transform.scale(scale:v,child:child),child:const CircleAvatar(radius:55,backgroundColor:azul,child:Icon(Icons.check,size:65,color:vino))),const Titulo('¡Pedido de prueba confirmado!'),Text('Total: ${dinero(pedido.total)}'),const Text('Guardado únicamente durante esta sesión.',textAlign:TextAlign.center),const SizedBox(height:24),FilledButton(onPressed:()=>Navigator.popUntil(context,(r)=>r.isFirst),child:const Text('Volver al menú'))]))));}
class Historial extends StatelessWidget {final List<Pedido> pedidos;const Historial({super.key,required this.pedidos});@override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Mis pedidos')),body:pedidos.isEmpty?const Center(child:Text('Todavía no tienes pedidos de prueba.')):ListView(padding:const EdgeInsets.all(16),children:[for(final p in pedidos.reversed)Card(color:Colors.white,child:ExpansionTile(title:Text('Pedido de prueba · ${dinero(p.total)}'),subtitle:Text('${p.fecha.day}/${p.fecha.month}/${p.fecha.year} ${p.fecha.hour}:${p.fecha.minute.toString().padLeft(2,'0')}'),children:[for(final i in p.items.entries)ListTile(title:Text(i.key.nombre),trailing:Text('${i.value} × ${dinero(i.key.precio)}'))]))]));}
