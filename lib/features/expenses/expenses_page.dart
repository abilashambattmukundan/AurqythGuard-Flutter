import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';

class ExpensesPage extends ConsumerStatefulWidget {
  const ExpensesPage({super.key});
  @override
  ConsumerState<ExpensesPage> createState() => _ExpensesPageState();
}
class _ExpensesPageState extends ConsumerState<ExpensesPage> {
  late Future<List<Map<String,dynamic>>> _future;
  final _amount=TextEditingController(),_description=TextEditingController();
  String _currency='INR';
  bool _sending=false;
  @override
  void initState(){super.initState();_future=_load();}
  Future<List<Map<String,dynamic>>> _load()=>ref.read(apiRepositoryProvider).list('/expenses/me');
  Future<void> _submit() async {
    final amount=double.tryParse(_amount.text);
    if(amount==null||amount<=0||_description.text.trim().isEmpty){
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Enter a valid amount and description.')));return;
    }
    setState(()=>_sending=true);
    try{
      await ref.read(apiRepositoryProvider).post('/expenses',data:{'amount':amount,'currency':_currency,'description':_description.text.trim()});
      _amount.clear();_description.clear();setState(()=>_future=_load());
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Expense claim submitted.')));
    }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Expense submission failed: $e')));}
    finally{if(mounted)setState(()=>_sending=false);}
  }
  @override
  void dispose(){_amount.dispose();_description.dispose();super.dispose();}
  @override
  Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(16),children:[
    const SectionTitle('Expenses',subtitle:'Submit claims and track review status.'),
    const SizedBox(height:12),
    GlassCard(child:Column(children:[
      TextField(controller:_amount,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Amount')),
      const SizedBox(height:8),
      DropdownButtonFormField<String>(initialValue:_currency,decoration:const InputDecoration(labelText:'Currency'),items:const ['INR','USD','AED','EUR','GBP'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setState(()=>_currency=v??'INR')),
      const SizedBox(height:8),
      TextField(controller:_description,minLines:2,maxLines:4,decoration:const InputDecoration(labelText:'Expense description')),
      const SizedBox(height:10),
      SizedBox(width:double.infinity,child:ElevatedButton(onPressed:_sending?null:_submit,child:_sending?const CircularProgressIndicator():const Text('Submit expense claim'))),
    ])),
    const SizedBox(height:18),const SectionTitle('My claims'),const SizedBox(height:8),
    FutureBuilder<List<Map<String,dynamic>>>(future:_future,builder:(context,s){
      if(s.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
      if(s.hasError)return GlassCard(child:Text('Claims could not be loaded: ${s.error}'));
      if((s.data??[]).isEmpty)return const GlassCard(child:Text('No expense claims found.',style:TextStyle(color:AppColors.muted)));
      return Column(children:s.data!.map((e)=>Padding(padding:const EdgeInsets.only(bottom:8),child:GlassCard(child:ListTile(
        contentPadding:EdgeInsets.zero,
        title:Text('${fieldValue(e,['amount'])} ${fieldValue(e,['currency'])}'),
        subtitle:Text(fieldValue(e,['description'])),
        trailing:Text(fieldValue(e,['state','status']),style:const TextStyle(color:AppColors.cyan,fontSize:10)),
      )))).toList());
    }),
    const SizedBox(height:8),
    const Text('The current backend does not expose reimbursement statements or expense-proof upload. Claims are submitted with amount, currency and description.',style:TextStyle(color:AppColors.muted,fontSize:11)),
  ]);
}
