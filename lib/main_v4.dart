import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  String get imagen => {'Torta de huevo':'torta_huevo','Chilaquiles verdes':'chilaquiles','Agua de jamaica':'agua_jamaica','Café americano':'cafe_americano','Muffin':'muffin','Chilaquiles + café gratis':'chilaquiles','Combo TESE':'chilaquiles','Combo estudiante':'torta_huevo'}[nombre] ?? 'producto';
  const Producto(this.nombre, this.categoria, this.descripcion, this.precio, this.stock, this.icono);
}
const menu = [
  Producto('Torta de huevo','Desayunos','Torta preparada con huevo.',32,12,Icons.breakfast_dining),
  Producto('Chilaquiles verdes','Comidas','Chilaquiles con salsa verde.',48,8,Icons.restaurant),
  Producto('Agua de jamaica','Bebidas','Agua fresca de jamaica.',18,20,Icons.local_drink),
  Producto('Café americano','Bebidas','Café caliente recién preparado.',22,18,Icons.coffee),
  Producto('Muffin','Postres','Pan dulce individual.',30,12,Icons.cake),
];
const promos = [
  Producto('Chilaquiles + café gratis','Promociones','En la compra de chilaquiles, llévate un café americano gratis.',48,8,Icons.coffee),
  Producto('Combo TESE','Promociones','Chilaquiles verdes + agua de jamaica + muffin.',85,8,Icons.restaurant),
  Producto('Combo estudiante','Promociones','Torta de huevo + agua de jamaica + muffin.',70,12,Icons.lunch_dining),
];
class Pedido {
  final Map<Producto,int> items;
  final DateTime fecha = DateTime.now();
  int numero=0;
  int etapa=0;
  String get folio => "#TESE-${numero.toString().padLeft(3, '0')}";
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
    home:const Bienvenida());
}
class Inicio extends StatefulWidget {
  final bool registroInicial;
  const Inicio({super.key,this.registroInicial=false});
  @override State<Inicio> createState()=>_InicioState();
}
class _InicioState extends State<Inicio> {
  final form=GlobalKey<FormState>();
  final correo=TextEditingController(), clave=TextEditingController(), nombre=TextEditingController(), confirmar=TextEditingController();
  bool admin=false;
  late bool registro=widget.registroInicial;
  bool ocultar=true;
  @override void dispose(){correo.dispose();clave.dispose();nombre.dispose();confirmar.dispose();super.dispose();}
  void entrar(){
    if(!form.currentState!.validate())return;
    if(registro){
      setState((){registro=false;admin=false;clave.clear();confirmar.clear();});
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Cuenta creada correctamente (demo). Inicia sesión.')));
      return;
    }
    Navigator.pushAndRemoveUntil(context,MaterialPageRoute(builder:(_)=>Catalogo(nombre:nombre.text.trim().isNotEmpty?nombre.text.trim():correo.text.trim().split('@').first,admin:admin)),(r)=>false);
  }
  InputDecoration campo(String texto,IconData icono)=>InputDecoration(labelText:texto,prefixIcon:Icon(icono,color:vino),filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(18),borderSide:BorderSide.none));
  @override Widget build(BuildContext context)=>Scaffold(body:SafeArea(child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:480),child:SingleChildScrollView(padding:const EdgeInsets.all(24),child:Form(key:form,child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    Row(children:[const CircleAvatar(backgroundColor:vino,child:Icon(Icons.coffee,color:marfil)),const SizedBox(width:12),const Text('Cafetería TESE',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold,color:vino))]),
    const SizedBox(height:24),Titulo(registro?'Crear cuenta':'Iniciar sesión'),
    const Text('Acceso de demostración. No uses tu contraseña real.'),const SizedBox(height:16),
    if(!registro)...[const Text('¿Cómo deseas ingresar?'),const SizedBox(height:8),SegmentedButton<bool>(segments:const [ButtonSegment(value:false,label:Text('Cliente'),icon:Icon(Icons.person)),ButtonSegment(value:true,label:Text('Administrador'),icon:Icon(Icons.admin_panel_settings))],selected:{admin},onSelectionChanged:(v)=>setState(()=>admin=v.first)),const SizedBox(height:16)],
    if(registro)...[TextFormField(controller:nombre,decoration:campo('Nombre completo',Icons.person_outline),validator:(v)=>v==null||v.trim().isEmpty?'Escribe tu nombre':null),const SizedBox(height:12)],
    TextFormField(controller:correo,keyboardType:TextInputType.emailAddress,decoration:campo('Correo institucional',Icons.mail_outline),validator:(v)=>v==null||!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())?'Escribe un correo válido':null),const SizedBox(height:12),
    TextFormField(controller:clave,obscureText:ocultar,decoration:campo('Contraseña de prueba',Icons.lock_outline).copyWith(suffixIcon:IconButton(onPressed:()=>setState(()=>ocultar=!ocultar),icon:Icon(ocultar?Icons.visibility_outlined:Icons.visibility_off_outlined))),validator:(v)=>v==null||v.length<6?'Usa al menos 6 caracteres':null),
    if(registro)...[const SizedBox(height:12),TextFormField(controller:confirmar,obscureText:ocultar,decoration:campo('Confirmar contraseña',Icons.lock_outline),validator:(v)=>v!=clave.text?'Las contraseñas no coinciden':null)],
    const SizedBox(height:20),FilledButton(onPressed:entrar,child:Text(registro?'Registrarme (demo)':'Iniciar sesión')),
    TextButton(onPressed:()=>setState(()=>registro=!registro),child:Text(registro?'Ya tengo cuenta':'¿No tienes cuenta? Regístrate')),
    const Text('Prototipo local · sin autenticación real',textAlign:TextAlign.center,style:TextStyle(fontSize:12)),
  ])))))));
}
class Catalogo extends StatefulWidget {
  final String nombre;
  final bool admin;
  const Catalogo({super.key,this.nombre="alumno",this.admin=false});
  @override State<Catalogo> createState()=>CatalogoState();
}
class CatalogoState extends State<Catalogo> {
  final carrito=<Producto,int>{}; final historial=pedidosDemo;
  final productos=productosDemo;
  String filtro='Todos', busqueda=''; bool sonido=true;
  int pestana=0;
  final buscador=TextEditingController();
  void navegar(int i) { if(i==2){abrirCarrito();return;} setState(()=>pestana=i); }
  void repetir(Pedido pedido) {
    int agregados=0, faltantes=0;
    setState(() { for(final item in pedido.items.entries) {
      final p=item.key; final actual=carrito[p]??0;
      final disponibles=math.max(0,stockRestante(p)-actual);
      final n=math.min(disponibles,item.value);
      if(n>0) carrito[p]=actual+n;
      agregados+=n; faltantes+=item.value-n;
    }});
    if(agregados>0) tono(1000);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(agregados==0?'No hay existencias adicionales disponibles.':'$agregados artículos agregados. $faltantes no disponibles.')));
    if(agregados>0) abrirCarrito();
  }
  int usados(Producto p, Map<Producto,int> items)=>items.entries.fold<int>(0,(s,e)=>s+e.value*(componentes(e.key)[p]??0));
  Map<Producto,int> componentes(Producto p)=>p==promos[0]?{menu[1]:1,menu[3]:1}:p==promos[1]?{menu[1]:1,menu[2]:1,menu[4]:1}:p==promos[2]?{menu[0]:1,menu[2]:1,menu[4]:1}:{p:1};
  int stockRestante(Producto p){
    final otros=Map<Producto,int>.of(carrito)..remove(p);
    return componentes(p).entries.map((e)=>math.max(0,(e.key.stock-historial.fold<int>(0,(s,o)=>s+usados(e.key,o.items))-usados(e.key,otros))~/e.value)).reduce(math.min);
  }
  Widget promociones()=>Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    const Titulo('Promoción del día'),
    for(final p in promos)...[
      if(p==promos[1])const Titulo('Combos estudiantiles'),
      Card(color:Colors.white,clipBehavior:Clip.antiAlias,child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        SizedBox(height:145,child:Foto(nombre:p.imagen,icono:p.icono)),
        Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(p.nombre,style:const TextStyle(color:vino,fontSize:20,fontWeight:FontWeight.bold)),Text(p.descripcion),
          Row(children:[Text(dinero(p.precio),style:const TextStyle(color:vino,fontSize:22,fontWeight:FontWeight.bold)),const SizedBox(width:8),Text(dinero(componentes(p).entries.fold<int>(0,(s,e)=>s+e.key.precio*e.value)),style:const TextStyle(decoration:TextDecoration.lineThrough))]),
          FilledButton.icon(onPressed:(carrito[p]??0)<stockRestante(p)?()=>cambiar(p,(carrito[p]??0)+1):null,icon:const Icon(Icons.add_shopping_cart),label:const Text('Agregar al carrito'))
        ]))
      ])),
    ]
  ]);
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
  @override void dispose() { buscador.dispose(); _audio.dispose(); super.dispose(); }
  void alternarSonido() {
    setState(() => sonido = !sonido);
    if (sonido) { tono(1000); } else { _audio.stop(); }
  }
  void cambiar(Producto p,int n){if(n<0||n>stockRestante(p))return;setState((){if(n==0){carrito.remove(p);}else{carrito[p]=n;}});tono(n == 0 ? 420 : 850);}
  void registrar(Pedido pedido){setState((){pedido.numero=historial.length+1;historial.add(pedido);carrito.clear();pestana=0;});}
  void abrirCarrito()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>Carrito(estado:this)));
  @override Widget build(BuildContext context){
    if(widget.admin)return PanelAdmin(estado:this);
    final visibles=productos.where((p)=>(filtro=='Todos'||p.categoria==filtro)&&p.nombre.toLowerCase().contains(busqueda.toLowerCase())).toList();
    return Scaffold(appBar:AppBar(title:const Text('CAFETESE',style:TextStyle(fontFamily:'Georgia',fontWeight:FontWeight.bold)),actions:[IconButton(tooltip:'Cerrar sesión',onPressed:()=>Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>const Bienvenida())),icon:const Icon(Icons.logout)),IconButton(tooltip: sonido ? 'Desactivar sonido' : 'Activar sonido',onPressed:alternarSonido,icon:Icon(sonido?Icons.volume_up:Icons.volume_off)),IconButton(onPressed:abrirCarrito,icon:Badge(label:Text('$cantidad'),child:const Icon(Icons.shopping_bag_outlined)))]),
      body:pestana==3?Historial(estado:this):pestana==4?ListView(padding:const EdgeInsets.all(24),children:[const CircleAvatar(radius:42,backgroundColor:azul,child:Icon(Icons.person,size:42,color:vino)),Titulo(widget.nombre),const Text('Cuenta de demostración'),SwitchListTile(title:const Text('Sonidos'),value:sonido,onChanged:(_)=>alternarSonido()),FilledButton(onPressed:()=>Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>const Bienvenida())),child:const Text('Cerrar sesión'))]):ListView(padding:const EdgeInsets.all(16),children:[
        if(pestana==0)...[Titulo('Hola, ${widget.nombre}'),const Text('¿Qué se te antoja hoy?'),const SizedBox(height:12),const Portada(),const SizedBox(height:16),promociones(),const SizedBox(height:16)],
        TextField(controller:buscador,onChanged:(v)=>setState(()=>busqueda=v),decoration:InputDecoration(hintText:'Buscar en el menú',prefixIcon:const Icon(Icons.search),filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(16),borderSide:BorderSide.none))),
        const SizedBox(height:12),SingleChildScrollView(scrollDirection:Axis.horizontal,child:Row(children:['Todos','Desayunos','Comidas','Bebidas','Postres'].map((c)=>Padding(padding:const EdgeInsets.only(right:6),child:ChoiceChip(avatar:Icon({'Todos':Icons.restaurant_menu,'Desayunos':Icons.breakfast_dining,'Comidas':Icons.restaurant,'Bebidas':Icons.local_cafe,'Postres':Icons.cake}[c],color:filtro==c?marfil:vino),selectedColor:vino,labelStyle:TextStyle(color:filtro==c?marfil:vino),label:Text(c),selected:filtro==c,onSelected:(_)=>setState(()=>filtro=c)))).toList())),
        const SizedBox(height:16),Titulo(pestana==0?'Explora nuestro menú':'Menú disponible'),
        if(visibles.isEmpty) const Padding(padding:EdgeInsets.all(24),child:Text('No se encontraron productos.')),
        GridView.builder(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),gridDelegate:const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent:280,mainAxisExtent:265,crossAxisSpacing:12,mainAxisSpacing:12),itemCount:visibles.length,itemBuilder:(_,i){final p=visibles[i];return Card(color:Colors.white,clipBehavior:Clip.antiAlias,child:InkWell(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>Detalle(p:p,estado:this))),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[Expanded(child:Foto(nombre:p.imagen,icono:p.icono)),Padding(padding:const EdgeInsets.all(10),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('${stockRestante(p)-(carrito[p]??0)} disponibles',style:const TextStyle(fontSize:12)),Text(p.nombre,maxLines:1,overflow:TextOverflow.ellipsis),Row(children:[Expanded(child:Text(dinero(p.precio),style:const TextStyle(color:vino,fontWeight:FontWeight.bold,fontSize:18))),IconButton.filled(onPressed:(carrito[p]??0)<stockRestante(p)?()=>cambiar(p,(carrito[p]??0)+1):null,icon:const Icon(Icons.add))])]))])));})]),
      bottomNavigationBar:SafeArea(top:false,child:Material(color:Colors.white,elevation:8,child:Row(children:List.generate(5,(i){
        final iconos=[Icons.home_outlined,Icons.restaurant_menu,Icons.shopping_cart_outlined,Icons.receipt_long,Icons.person_outline];
        final nombres=['Inicio','Menú','Carrito','Mis pedidos','Perfil'];
        return Expanded(child:InkWell(onTap:()=>navegar(i),child:Padding(padding:const EdgeInsets.symmetric(vertical:8),child:Column(mainAxisSize:MainAxisSize.min,children:[
          AnimatedContainer(duration:const Duration(milliseconds:200),width:i==2?48:38,height:i==2?48:38,decoration:BoxDecoration(shape:BoxShape.circle,color:i==2?vino:pestana==i?azul:Colors.transparent),child:Center(child:i==2?Badge(isLabelVisible:cantidad>0,label:Text('$cantidad'),child:const Icon(Icons.shopping_cart_outlined,color:marfil)):Icon(iconos[i],color:vino))),
          Text(nombres[i],maxLines:1,style:const TextStyle(fontSize:10,color:vino))
        ])))) ;
      })))));

  }
}
class Titulo extends StatelessWidget {final String texto;const Titulo(this.texto,{super.key});@override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.symmetric(vertical:8),child:Text(texto,style:const TextStyle(color:vino,fontSize:21,fontWeight:FontWeight.bold)));}
class BannerInfo extends StatelessWidget {final String titulo,texto;final IconData icono;const BannerInfo({super.key,required this.titulo,required this.texto,required this.icono});@override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:vino,borderRadius:BorderRadius.circular(18)),child:Row(children:[CircleAvatar(backgroundColor:azul,child:Icon(icono,color:vino)),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(titulo,style:const TextStyle(color:marfil,fontWeight:FontWeight.bold,fontSize:18)),Text(texto,style:const TextStyle(color:marfil))]))]));}
class Detalle extends StatefulWidget {final Producto p;final CatalogoState estado;const Detalle({super.key,required this.p,required this.estado});@override State<Detalle> createState()=>_DetalleState();}
class _DetalleState extends State<Detalle>{int n=1;@override Widget build(BuildContext context){final p=widget.p;final disponibles=widget.estado.stockRestante(p)-(widget.estado.carrito[p]??0);return Scaffold(appBar:AppBar(title:const Text('Detalle del producto')),body:ListView(padding:const EdgeInsets.all(20),children:[ClipRRect(borderRadius:BorderRadius.circular(20),child:SizedBox(height:260,child:Foto(nombre:p.imagen,icono:p.icono))),Titulo(p.nombre),Text(p.descripcion),Titulo(dinero(p.precio)),Text('$disponibles disponibles'),Row(mainAxisAlignment:MainAxisAlignment.center,children:[IconButton(onPressed:n>1?()=>setState(()=>n--):null,icon:const Icon(Icons.remove_circle_outline)),AnimatedSwitcher(duration:const Duration(milliseconds:180),child:Text('$n',key:ValueKey(n),style:const TextStyle(fontSize:24))),IconButton(onPressed:n<disponibles?()=>setState(()=>n++):null,icon:const Icon(Icons.add_circle_outline))]),FilledButton(onPressed:n<=disponibles?(){widget.estado.cambiar(p,(widget.estado.carrito[p]??0)+n);Navigator.pop(context);}:null,child:Text('Agregar al carrito · ${dinero(p.precio*n)}'))]));}}
class Carrito extends StatefulWidget {final CatalogoState estado;const Carrito({super.key,required this.estado});@override State<Carrito> createState()=>_CarritoState();}
class _CarritoState extends State<Carrito>{@override Widget build(BuildContext context){final e=widget.estado;return Scaffold(appBar:AppBar(title:const Text('Mi carrito')),body:e.carrito.isEmpty?const Center(child:Text('Tu carrito está vacío')):ListView(padding:const EdgeInsets.all(16),children:[for(final item in e.carrito.entries)Card(color:Colors.white,child:Padding(padding:const EdgeInsets.all(12),child:Column(children:[ListTile(leading:ClipRRect(borderRadius:BorderRadius.circular(10),child:SizedBox(width:54,height:54,child:Foto(nombre:item.key.imagen,icono:item.key.icono))),title:Text(item.key.nombre),subtitle:Text(dinero(item.key.precio)),trailing:IconButton(onPressed:()=>setState(()=>e.cambiar(item.key,0)),icon:const Icon(Icons.delete_outline))),Row(children:[IconButton(onPressed:()=>setState(()=>e.cambiar(item.key,item.value-1)),icon:const Icon(Icons.remove)),AnimatedSwitcher(duration:const Duration(milliseconds:180),child:Text('${item.value}',key:ValueKey(item.value))),IconButton(onPressed:item.value<e.stockRestante(item.key)?()=>setState(()=>e.cambiar(item.key,item.value+1)):null,icon:const Icon(Icons.add)),const Spacer(),Text(dinero(item.key.precio*item.value),style:const TextStyle(fontWeight:FontWeight.bold,color:vino))])]))),const SizedBox(height:12),Titulo('Total: ${dinero(e.total)}'),FilledButton(onPressed:()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>Confirmacion(estado:e)));if(mounted)setState((){});},child:const Text('Continuar al pedido'))]));}}
class Confirmacion extends StatefulWidget {final CatalogoState estado;const Confirmacion({super.key,required this.estado});@override State<Confirmacion> createState()=>_ConfirmacionState();}
class _ConfirmacionState extends State<Confirmacion>{bool confirmado=false;@override Widget build(BuildContext context){final e=widget.estado;return Scaffold(appBar:AppBar(title:const Text('Confirmar pedido')),body:ListView(padding:const EdgeInsets.all(16),children:[const BannerInfo(titulo:'¡Casi está listo!',texto:'Revisa tu pedido antes de confirmar.',icono:Icons.fact_check_outlined),const Titulo('Resumen de tu pedido'),Card(color:Colors.white,child:Column(children:[for(final item in e.carrito.entries)ListTile(leading:CircleAvatar(backgroundColor:azul,child:Icon(item.key.icono,color:vino)),title:Text(item.key.nombre),subtitle:Text('${item.value} × ${dinero(item.key.precio)}'),trailing:Text(dinero(item.key.precio*item.value)))])),const Titulo('Información de entrega'),const Card(color:Colors.white,child:Column(children:[ListTile(leading:Icon(Icons.place_outlined,color:vino),title:Text('Recoger en cafetería'),subtitle:Text('Entrega presencial')),ListTile(leading:Icon(Icons.schedule,color:vino),title:Text('Tiempo estimado'),subtitle:Text('20 minutos (ejemplo)'))])),Card(color:Colors.white,child:ListTile(title:Text('Total · ${e.cantidad} artículos'),trailing:Text(dinero(e.total),style:const TextStyle(fontSize:22,fontWeight:FontWeight.bold,color:vino)))),const Padding(padding:EdgeInsets.all(12),child:Text('Modo de prueba: no se enviará ningún pedido a Firebase.')),FilledButton(onPressed:confirmado||e.carrito.isEmpty?null:(){setState(()=>confirmado=true);final pedido=Pedido(e.carrito);e.registrar(pedido);e.tono(1250);Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>Exito(pedido:pedido)));},child:const Text('Confirmar pedido de prueba')),TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Volver al carrito'))]));}}
class Exito extends StatelessWidget {final Pedido pedido;const Exito({super.key,required this.pedido});@override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Pedido confirmado')),body:Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[TweenAnimationBuilder<double>(tween:Tween(begin:0,end:1),duration:const Duration(milliseconds:500),builder:(_,v,child)=>Transform.scale(scale:v,child:child),child:const CircleAvatar(radius:55,backgroundColor:azul,child:Icon(Icons.check,size:65,color:vino))),const Titulo('¡Pedido realizado!'),Text(pedido.folio,style:const TextStyle(fontSize:26,fontWeight:FontWeight.bold,color:vino)),Text('Total: ${dinero(pedido.total)}'),const Text('Guardado únicamente durante esta sesión.',textAlign:TextAlign.center),const SizedBox(height:24),FilledButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>EstadoPedido(pedido:pedido))),icon:const Icon(Icons.timeline),label:const Text('Consultar estado')),const SizedBox(height:8),OutlinedButton(onPressed:()=>Navigator.popUntil(context,(r)=>r.isFirst),child:const Text('Volver al menú'))]))));}
class Historial extends StatelessWidget {
  final CatalogoState estado;
  const Historial({super.key,required this.estado});
  @override Widget build(BuildContext context)=>estado.historial.isEmpty?const Center(child:Text('Todavía no tienes pedidos de prueba.')):ListView(padding:const EdgeInsets.all(16),children:[
    const Titulo('Mis pedidos'),const Text('Disfruta nuevamente tus favoritos.'),
    for(final p in estado.historial.reversed) Card(color:Colors.white,child:Padding(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      ExpansionTile(leading:const CircleAvatar(backgroundColor:azul,child:Icon(Icons.shopping_bag_outlined,color:vino)),title:Text('${p.folio} · ${dinero(p.total)}'),subtitle:Text('${p.fecha.day}/${p.fecha.month}/${p.fecha.year} ${p.fecha.hour}:${p.fecha.minute.toString().padLeft(2,'0')}'),children:[for(final i in p.items.entries)ListTile(title:Text(i.key.nombre),trailing:Text('${i.value} × ${dinero(i.key.precio)}'))]),
      OutlinedButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>EstadoPedido(pedido:p))),icon:const Icon(Icons.schedule),label:const Text('Consultar estado')),
      FilledButton.icon(onPressed:()=>estado.repetir(p),icon:const Icon(Icons.refresh),label:const Text('Volver a ordenar'))
    ])))
  ]);
}

// Fotografías locales: si aún no existen, se muestra un icono.
class Foto extends StatelessWidget {
  final String nombre;
  final IconData icono;
  const Foto({super.key,required this.nombre,required this.icono});
  static final Future<AssetManifest> manifiesto=AssetManifest.loadFromAssetBundle(rootBundle);
  Widget respaldo()=>ColoredBox(color:azul.withAlpha(95),child:Center(child:Icon(icono,size:48,color:vino)));
  @override Widget build(BuildContext context)=>FutureBuilder<AssetManifest>(future:manifiesto,builder:(context,snapshot){
    final archivos=snapshot.data?.listAssets()??[];
    final coincidencias=archivos.where((a){final ruta=a.toLowerCase();return ['jpg','jpeg','png','webp'].any((ext)=>ruta=='assets/images/${nombre.toLowerCase()}.$ext');});
    if(coincidencias.isEmpty)return respaldo();
    return Image.asset(coincidencias.first,fit:BoxFit.cover,width:double.infinity,errorBuilder:(_,error,stack){debugPrint('Imagen $nombre: $error');return respaldo();});
  });
}
class Portada extends StatelessWidget {
  const Portada({super.key});
  @override Widget build(BuildContext context)=>ClipRRect(
    borderRadius:BorderRadius.circular(24),
    child:Container(height:190,color:vino,child:Row(children:[
      const Expanded(flex:3,child:Padding(padding:EdgeInsets.all(18),child:Column(mainAxisAlignment:MainAxisAlignment.center,crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text('CAFETESE • ENTRE CLASES',style:TextStyle(color:azul,fontSize:10,fontWeight:FontWeight.bold)),
        SizedBox(height:8),Text('Tu pausa favorita',style:TextStyle(color:marfil,fontSize:25,fontWeight:FontWeight.bold)),
        SizedBox(height:8),Text('Pide con anticipación y recoge en cafetería.',style:TextStyle(color:marfil,fontSize:13)),
      ]))),
      const Expanded(flex:2,child:SizedBox.expand(child:Foto(nombre:'banner',icono:Icons.coffee))),
    ])),
  );
}

class Bienvenida extends StatelessWidget {
  const Bienvenida({super.key});
  void abrir(BuildContext context,bool registro)=>Navigator.push(context,MaterialPageRoute(builder:(_)=>Inicio(registroInicial:registro)));
  @override Widget build(BuildContext context) {
    final acceso=Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Row(children:[Container(padding:const EdgeInsets.all(9),decoration:BoxDecoration(color:vino,borderRadius:BorderRadius.circular(9)),child:const Icon(Icons.coffee,color:marfil)),const SizedBox(width:10),const Text('TESE',style:TextStyle(color:vino,fontWeight:FontWeight.bold,fontSize:18))]),
      const SizedBox(height:16),const Text('Cafetería TESE',style:TextStyle(fontSize:32,fontWeight:FontWeight.bold,color:vino)),
      const SizedBox(height:8),const Text('Ordena con anticipación y recoge tu pedido en la cafetería.'),const SizedBox(height:20),
      FilledButton.icon(onPressed:()=>abrir(context,false),icon:const Icon(Icons.login),label:const Text('Iniciar sesión')),
      const SizedBox(height:10),OutlinedButton.icon(onPressed:()=>abrir(context,true),icon:const Icon(Icons.person_add_alt_1),label:const Text('Crear cuenta'),style:OutlinedButton.styleFrom(foregroundColor:vino,side:const BorderSide(color:vino),padding:const EdgeInsets.all(14))),
    ]);
    final panel=Container(height:260,clipBehavior:Clip.antiAlias,decoration:BoxDecoration(color:vino,borderRadius:BorderRadius.circular(16)),child:Stack(children:[
      Positioned(top:16,right:16,child:CircleAvatar(radius:28,backgroundColor:azul.withAlpha(100))),
      Positioned(bottom:12,left:12,child:CircleAvatar(radius:20,backgroundColor:azul.withAlpha(80))),
      Center(child:Padding(padding:const EdgeInsets.all(18),child:Row(mainAxisAlignment:MainAxisAlignment.center,children:[
        for(final (i,icono,texto) in [(0,Icons.restaurant_menu,'Menú'),(1,Icons.coffee,'Café'),(2,Icons.schedule,'Pedido')])
          Flexible(child:Transform.translate(offset:Offset(0,i==1?-10:0),child:Container(width:76,height:96,margin:const EdgeInsets.symmetric(horizontal:4),decoration:BoxDecoration(color:i==1?azul:marfil,borderRadius:BorderRadius.circular(9)),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(icono,color:vino,size:28),const SizedBox(height:8),Text(texto,style:const TextStyle(color:vino,fontWeight:FontWeight.bold,fontSize:12))])))),
      ]))),
    ]));
    return Scaffold(body:SafeArea(child:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(24),child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:850),child:LayoutBuilder(builder:(context,c)=>c.maxWidth>=650?Row(children:[Expanded(child:acceso),const SizedBox(width:32),Expanded(child:panel)]):Column(mainAxisSize:MainAxisSize.min,children:[acceso,const SizedBox(height:24),panel])))))));
  }
}

final pedidosDemo=<Pedido>[];
final productosDemo=<Producto>[...menu];
const etapas=['Recibido','En preparación','Listo','Entregado'];
class EstadoPedido extends StatelessWidget {
 final Pedido pedido;
 const EstadoPedido({super.key,required this.pedido});
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Estado del pedido')),body:ListView(padding:const EdgeInsets.all(24),children:[Titulo('Pedido ${pedido.folio}'),Text('Estado actual: ${etapas[pedido.etapa]}'),Card(color:Colors.white,child:Column(children:[for(int i=0;i<etapas.length;i++)ListTile(leading:Icon(i<=pedido.etapa?Icons.check_circle:Icons.radio_button_unchecked,color:i<=pedido.etapa?vino:Colors.grey),title:Text(etapas[i]),trailing:i==pedido.etapa?const Text('Actual'):null)])),Card(color:Colors.white,child:Column(children:[const Titulo('Resumen'),for(final item in pedido.items.entries)ListTile(title:Text('${item.value} × ${item.key.nombre}'),trailing:Text(dinero(item.key.precio*item.value))),ListTile(title:const Text('Total'),trailing:Text(dinero(pedido.total)))])),const Text('Seguimiento local de demostración.'),OutlinedButton(onPressed:()=>Navigator.popUntil(context,(r)=>r.isFirst),child:const Text('Regresar al menú'))]));
}
class PanelAdmin extends StatefulWidget {
 final CatalogoState estado;
 const PanelAdmin({super.key,required this.estado});
 @override State<PanelAdmin> createState()=>_PanelAdminState();
}
class _PanelAdminState extends State<PanelAdmin> {
 int tab=0;
 Future<void> agregar() async {
 final nombre=TextEditingController(),precio=TextEditingController(),stock=TextEditingController();
 final p=await showDialog<Producto>(context:context,builder:(c)=>AlertDialog(title:const Text('Agregar producto'),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:nombre,decoration:const InputDecoration(labelText:'Nombre')),TextField(controller:precio,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Precio entero en pesos')),TextField(controller:stock,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Existencias'))])),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Cancelar')),FilledButton(onPressed:(){final a=int.tryParse(precio.text),b=int.tryParse(stock.text);if(nombre.text.trim().isEmpty||a==null||a<=0||b==null||b<0)return;Navigator.pop(c,Producto(nombre.text.trim(),'Comidas','Producto de demostración',a,b,Icons.restaurant));},child:const Text('Guardar'))]));
 nombre.dispose();precio.dispose();stock.dispose();if(p!=null&&mounted)setState(()=>productosDemo.add(p));
 }
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Cafetería TESE · Administrador'),actions:[IconButton(onPressed:widget.estado.alternarSonido,icon:Icon(widget.estado.sonido?Icons.volume_up:Icons.volume_off)),IconButton(onPressed:()=>Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>const Bienvenida())),icon:const Icon(Icons.logout))]),body:ListView(padding:const EdgeInsets.all(24),children:[if(tab==0)...[const Titulo('Panel administrativo'),const Text('Resumen de productos, disponibilidad y pedidos'),Wrap(spacing:12,runSpacing:12,children:[for(final dato in [('Productos',productosDemo.length),('Disponibles',productosDemo.where((p)=>widget.estado.stockRestante(p)>0).length),('Pedidos activos',pedidosDemo.where((p)=>p.etapa<3).length),('Pedidos totales',pedidosDemo.length)])SizedBox(width:170,child:Card(color:Colors.white,child:Padding(padding:const EdgeInsets.all(18),child:Column(children:[Text(dato.$1),Titulo('${dato.$2}')]))))]),const Titulo('Accesos rápidos'),FilledButton.icon(onPressed:agregar,icon:const Icon(Icons.add),label:const Text('Agregar producto')),OutlinedButton(onPressed:()=>setState(()=>tab=1),child:const Text('Gestionar productos')),OutlinedButton(onPressed:()=>setState(()=>tab=2),child:const Text('Gestionar pedidos'))],if(tab==1)...[const Titulo('Productos'),FilledButton(onPressed:agregar,child:const Text('Agregar producto')),for(final p in productosDemo)Card(color:Colors.white,child:ListTile(title:Text(p.nombre),subtitle:Text('${widget.estado.stockRestante(p)} disponibles'),trailing:Text(dinero(p.precio))))],if(tab==0||tab==2)...[const Titulo('Pedidos'),if(pedidosDemo.isEmpty)const Text('No hay pedidos todavía'),for(final p in pedidosDemo.reversed)Card(color:Colors.white,child:ListTile(title:Text('${p.folio} · ${dinero(p.total)}'),subtitle:Text(etapas[p.etapa]),trailing:DropdownButton<int>(value:p.etapa,items:[for(int i=0;i<etapas.length;i++)DropdownMenuItem(value:i,child:Text(etapas[i]))],onChanged:(v){if(v!=null){setState(()=>p.etapa=v);widget.estado.tono();}})))],const Text('Demostración local: sin permisos reales ni Firebase.')]),bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(i)=>setState(()=>tab=i),destinations:const [NavigationDestination(icon:Icon(Icons.dashboard),label:'Inicio'),NavigationDestination(icon:Icon(Icons.restaurant_menu),label:'Productos'),NavigationDestination(icon:Icon(Icons.receipt_long),label:'Pedidos')]));
}
