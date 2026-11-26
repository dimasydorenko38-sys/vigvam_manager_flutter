// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:vigvam_manager/components_of_screens/dynamic_update_card.dart';
// import 'package:vigvam_manager/dto/user/salary_response_dto.dart';
// import 'package:vigvam_manager/service/employee_service/access_provider.dart';
// import 'package:vigvam_manager/service/employee_service/data_provider.dart';
//
// class SalaryUpdateScreen extends StatelessWidget {
//   SalaryResponseDto salary;
//
//   SalaryUpdateScreen(this.salary, {super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     AccessProvider accessProvider = context.read<AccessProvider>();
//     DataProvider dataProvider = context.read<DataProvider>();
//     CardDataModel model = salary.toCardDataModelWithDropDown(accessProvider, dataProvider);
//     return Scaffold(
//       appBar: AppBar(),
//       body: Center(
//         child:
//         // DynamicUpdateCard(cardDataModel: model, onPressButton: (d) {}),
//         Text("data")
//       ),
//     );
//   }
// }
