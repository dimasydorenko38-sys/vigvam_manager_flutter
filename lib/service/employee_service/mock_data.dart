import 'package:flutter/material.dart';
import 'package:vigvam_manager/configurations/enum/role_user_enum.dart';
import 'package:vigvam_manager/configurations/enum/status_enum.dart';
import 'package:vigvam_manager/dto/organization/organization_names_response_dto.dart';
import 'package:vigvam_manager/dto/organization/organization_with_all_details_response_dto.dart';
import 'package:vigvam_manager/dto/organization/service-type_response_dto.dart';
import 'package:vigvam_manager/dto/organization/setting_lessons_time_response_dto.dart';
import 'package:vigvam_manager/dto/user/contract_employee_response_dto.dart';
import 'package:vigvam_manager/dto/user/employee_entity.dart';
import 'package:vigvam_manager/dto/user/employee_name_response_dto.dart';
import 'package:vigvam_manager/dto/user/role_user_response_dto.dart';
import 'package:vigvam_manager/dto/user/salary_response_dto.dart';
import 'package:vigvam_manager/dto/user/user_data.dart';

import '../../dto/organization/price_organization_response_dto.dart';

class MockData {
  final userData = UserData(login: "Shekera", name: "Дарʼя", lastName: "Шекера");
  final organizationNameList = [
    OrganizationNamesResponseDto(id: 1, organizationName: "VigVam Ха", organizationCity: "Харків", address: 'Полтавський шkях 9'),
    OrganizationNamesResponseDto(
      id: 2,
      organizationName: "Kyiv",
      organizationCity: "Kyiv",
      address: "Якась адреса",
      status: Status.ENABLED,
    ),
    OrganizationNamesResponseDto(id: 3, organizationName: "Kharkiv", organizationCity: "Kharkiv", status: Status.DISABLED),
  ];

  final userAccess = {
    1: [
      RoleUserResponseDto(
        apiName: "SUPER_ADMIN",
        displayName: "SUPER_ADMIN",
        navItems: ["ScheduleScreen", "Organizations", 'Prices', 'Employee', 'AllEmployee'],
      ),
      RoleUserResponseDto(
        apiName: "ADMIN",
        displayName: "ADMIN",
        navItems: ["ScheduleScreen", "Organizations", 'Prices', 'Employee'],
      ),
      RoleUserResponseDto(apiName: "TEACHER", displayName: "Спеціаліст", navItems: ["ScheduleScreen"]),
    ],
    2: [
      RoleUserResponseDto(apiName: "SUPER_ADMIN", displayName: "Super Admin", navItems: ["ScheduleScreen", "Organizations"]),
      RoleUserResponseDto(apiName: "TEACHER", displayName: "Teacher", navItems: ["ScheduleScreen"]),
    ],
  };

  final prices = [
    PriceOrganizationResponseDto(
      id: 1,
      activatedDate: DateTime.now(),
      serviceTypeId: 2,
      lessonType: "INDIVIDUAL",
      valueOnePay: 200,
      valueSubscriptionPay: 100,
      organizationId: 2,
    ),
    PriceOrganizationResponseDto(
      id: 2,
      activatedDate: DateTime.now(),
      serviceTypeId: 1,
      lessonType: "GROUP",
      valueOnePay: 200,
      valueSubscriptionPay: 100,
      organizationId: 2,
    ),
  ];

  final orgData = OrganizationWithAllDetailsResponseDto(
    id: 1,
    organizationName: "Полтавський шлях",
    organizationCity: "Харків",
    address: "вул. Полтавський шлях, 9",
    status: Status.ENABLED,
    settingLessonsTimesList: {
      "INDIVIDUAL": SettingLessonsTimeResponseDto(
        lessonType: "INDIVIDUAL",
        firstHourOfWork: const TimeOfDay(hour: 10, minute: 0),
        lastHourOfWork: const TimeOfDay(hour: 18, minute: 0),
        lessonDurationMinutes: 45,
        breakDurationMinutes: 15,
      ),
      "GROUP": SettingLessonsTimeResponseDto(
        lessonType: "GROUP",
        firstHourOfWork: const TimeOfDay(hour: 09, minute: 0),
        lastHourOfWork: const TimeOfDay(hour: 18, minute: 0),
        lessonDurationMinutes: 50,
        breakDurationMinutes: 10,
      ),
    },
    priceList: [
      PriceOrganizationResponseDto(
        id: 1,
        activatedDate: DateTime.now(),
        serviceTypeId: 2,
        lessonType: "INDIVIDUAL",
        valueOnePay: 200,
        valueSubscriptionPay: 100,
        organizationId: 2,
      ),
      PriceOrganizationResponseDto(
        id: 2,
        activatedDate: DateTime.now(),
        serviceTypeId: 1,
        lessonType: "GROUP",
        valueOnePay: 200,
        valueSubscriptionPay: 100,
        organizationId: 2,
      ),
    ],
  );

  Map<int, List<EmployeeNameResponseDto>> employeeNameByOrgMap = {
    1: const [
      EmployeeNameResponseDto(id: 1, name: "Дмитро", lastName: "Сидоренко"),
      EmployeeNameResponseDto(id: 4, name: "Олена", lastName: "Іванова"),
    ],
    2: const [EmployeeNameResponseDto(id: 4, name: "Олена", lastName: "Іванова")],
    3: const [EmployeeNameResponseDto(id: 5, name: "Дмитро", lastName: "Іванова")],
  };

  var lessonTypes = ["INDIVIDUAL", "GROUP"];
  var allServiceTypes = [
    ServiceTypeResponseDto(id: 1, serviceType: "LOGOPED", displayName: "Логопед", status: Status.ENABLED),
    ServiceTypeResponseDto(id: 2, serviceType: "SENSORIC", displayName: "Сенсорика", status: Status.ENABLED),
  ];
  var employeeEntity = EmployeeEntity(
    id: 1,
    login: "login",
    password: 'password',
    name: "name",
    lastName: "lastName",
    birthday: DateTime.now(),
    phone: "phone",
    createdDate: DateTime.now(),
    createdBy: 2,
    lastModifiedBy: 2,
    disableDate: DateTime.now(),
    status: Status.ENABLED,
  );

  static List<SalaryResponseDto> salaryList = [
    SalaryResponseDto(
      id: 1,
      serviceType: 1,
      lessonType: "INDIVIDUAL",
      value: 170,
      premiumValue: 20,
      contractEmployee: 1,
      activatedDate: DateTime.now(),
      createdById: 1,
      createdAt: DateTime.now(),
      lastModifiedBy: 1,
      lastModifiedDate: DateTime.now(),
      disableDate: DateTime.now(),
      status: Status.ENABLED,
    ),
    SalaryResponseDto(
      id: 2,
      serviceType: 1,
      lessonType: "GROUP",
      value: 100,
      premiumValue: 0,
      contractEmployee: 1,
      activatedDate: DateTime.now(),
      createdById: 1,
      createdAt: DateTime.now(),
      lastModifiedBy: 1,
      lastModifiedDate: DateTime.now(),
      disableDate: DateTime.now(),
      status: Status.ENABLED,
    ),
  ];

  ContractEmployeeResponseDto contract = ContractEmployeeResponseDto(
    id: 1,
    employee: 1,
    organization: 1,
    masterEmployee: 2,
    salary: salaryList,
    role: RoleUser.SUPER_ADMIN,
    disableDate: DateTime.now(),
    activatedDate: DateTime.now(),
    createdAt: DateTime.now(),
    createdBy: 1,
    lastModifiedBy: 1,
    lastModifiedDate: DateTime.now(),
    status: Status.ENABLED,
  );

  Map<int, List<EmployeeEntity>> allEmployeeEntityByOrgMap = {
    0:[EmployeeEntity(
      id: 0,
      login: "login - 0",
      password: 'password - 0',
      name: "name - 0",
      lastName: "lastName - 0",
      birthday: DateTime.now(),
      phone: "4356457",
      createdDate: DateTime.now(),
      createdBy: 2,
      lastModifiedBy: 2,
      disableDate: DateTime.now(),
      status: Status.ENABLED,
    )],
    1: [EmployeeEntity(
      id: 1,
      login: "login",
      password: 'password',
      name: "name",
      lastName: "lastName",
      birthday: DateTime.now(),
      phone: "phone",
      createdDate: DateTime.now(),
      createdBy: 2,
      lastModifiedBy: 2,
      disableDate: DateTime.now(),
      status: Status.ENABLED,
    ),EmployeeEntity(
      id: 2,
      login: "login",
      password: 'password',
      name: "name",
      lastName: "lastName",
      birthday: DateTime.now(),
      phone: "phone",
      createdDate: DateTime.now(),
      createdBy: 2,
      lastModifiedBy: 2,
      disableDate: DateTime.now(),
      status: Status.ENABLED,
    ),
    ]
  };
}
