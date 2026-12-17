import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';

class PayslipsPage extends ConsumerStatefulWidget {
  const PayslipsPage({super.key});
  @override
  ConsumerState<PayslipsPage> createState()=>_PayslipsPageState();
}
class _PayslipsPageState extends ConsumerState<PayslipsPage> {
  late Future<List<Map<String,dynamic>>> _future;
  @override
  void initState(){super.initState();_future=ref.read(apiRepositoryProvider).list('/payroll/me');}
  @override
  Widget build(BuildContext context)=>FutureBuilder<List<Map<String,dynamic>>>(future:_future,builder:(context,s)=>ListView(padding:const EdgeInsets.all(16),children:[
    const SectionTitle('My payroll records',subtitle:'Published payroll statements available to your employee account.'),
    const SizedBox(height:16),
    if(s.connectionState==ConnectionState.waiting)const Center(child:CircularProgressIndicator())
    else if(s.hasError)GlassCard(child:Text('Payroll records could not be loaded: ${s.error}'))
    else if((s.data??[]).isEmpty)const GlassCard(child:Text('No published payroll records are available.',style:TextStyle(color:AppColors.muted)))
    else ...s.data!.map((p)=>Padding(padding:const EdgeInsets.only(bottom:10),child:GlassCard(child:Row(children:[
      const Icon(Icons.receipt_long_outlined,color:AppColors.cyan,size:28),
      const SizedBox(width:12),
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text('${fieldValue(p,['month'])}/${fieldValue(p,['year'])}',style:const TextStyle(fontWeight:FontWeight.w700)),
        const SizedBox(height:4),
        Text('Net amount: ${fieldValue(p,['netAmount'])} ${fieldValue(p,['currency'])}',style:const TextStyle(color:AppColors.muted,fontSize:12)),
        Text(fieldValue(p,['reference']),style:const TextStyle(color:AppColors.muted,fontSize:10)),
      ])),
      const Icon(Icons.verified_outlined,color:AppColors.green),
    ])))),
    const SizedBox(height:8),
    const Text('The backend currently exposes published payroll records only. PDF payslip generation and download are not available; statutory payroll processing is outside this API.',style:TextStyle(color:AppColors.muted,fontSize:11)),
  ]));
}
