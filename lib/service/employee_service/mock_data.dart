import 'package:flutter/material.dart';
import 'package:vigvam_manager/configurations/enum/day_of_week.dart';
import 'package:vigvam_manager/configurations/enum/role_user_enum.dart';
import 'package:vigvam_manager/configurations/enum/status_enum.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';
import 'package:vigvam_manager/dto/lessons/lesson_response_dto.dart';
import 'package:vigvam_manager/dto/lessons/planning_lesson_response_dto.dart';
import 'package:vigvam_manager/dto/organization/organization_names_response_dto.dart';
import 'package:vigvam_manager/dto/organization/organization_with_all_details_response_dto.dart';
import 'package:vigvam_manager/dto/organization/service-type_response_dto.dart';
import 'package:vigvam_manager/dto/organization/setting_lessons_time_response_dto.dart';
import 'package:vigvam_manager/dto/schedule/conflict_response_dto.dart';
import 'package:vigvam_manager/dto/schedule/day_schedule_response_dto.dart';
import 'package:vigvam_manager/dto/schedule/notebook_schedule_dto.dart';
import 'package:vigvam_manager/dto/schedule/plan_schedule_response_dto.dart';
import 'package:vigvam_manager/dto/schedule/schedule_response_dto.dart';
import 'package:vigvam_manager/dto/user/children/%D1%81hild_name_response_dto.dart';
import 'package:vigvam_manager/dto/user/children/child_entity_dto.dart';
import 'package:vigvam_manager/dto/user/clients/clients_organizations_entity_dto.dart';
import 'package:vigvam_manager/dto/user/contract_employee_response_dto.dart';
import 'package:vigvam_manager/dto/user/employee_entity.dart';
import 'package:vigvam_manager/dto/user/employee_name_response_dto.dart';
import 'package:vigvam_manager/dto/user/role_user_response_dto.dart';
import 'package:vigvam_manager/dto/user/salary_response_dto.dart';
import 'package:vigvam_manager/dto/user/source_client_response_dto.dart';
import 'package:vigvam_manager/dto/user/user_data.dart';

import '../../dto/organization/price_organization_response_dto.dart';
import '../../dto/user/clients/client_entity_dto.dart';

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
        navItems: ["ScheduleScreen","PlanScheduleScreen","NotebookPlan", "Children", "Clients", "Organizations", 'Prices', 'Employee', 'AllEmployee'],
      ),
      RoleUserResponseDto(
        apiName: "ADMIN",
        displayName: "ADMIN",
        navItems: ["ScheduleScreen","PlanScheduleScreen", "Organizations", 'Prices', 'Employee'],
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
      weekendValue: 30,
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
      premiumValue: null,
      weekendValue: null,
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
    0: [
      EmployeeEntity(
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
      ),
    ],
    1: [
      EmployeeEntity(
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
      ),
      EmployeeEntity(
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
    ],
  };

  List<EmployeeNameResponseDto> employeeNamesList = [
    EmployeeNameResponseDto(id: 1, name: "Вероніка", lastName: "Кривонос"),
    EmployeeNameResponseDto(id: 2, name: "Каріна", lastName: "Величко"),
  ];

  List<ChildNameResponseDto> childrenNameList = [
    ChildNameResponseDto(
      id: 1,
      name: "Міра",
      lastName: "Сидоренко",
      secondName: "Дмитрівна",
      birthdayDate: DateTime.now(),
      status: Status.ENABLED,
    ),
    ChildNameResponseDto(
      id: 2,
      name: "Міра222",
      lastName: "Сидоренко222",
      secondName: "Дмитрівна",
      birthdayDate: DateTime.now(),
      status: Status.ENABLED,
    ),
    ChildNameResponseDto(
      id: 3,
      name: "Міра333",
      lastName: "Сидоренко333",
      secondName: "Дмитрівна",
      birthdayDate: DateTime.now(),
      status: Status.ENABLED,
    ),
  ];

  final List<ClientEntity> clientsEntities = [
    ClientEntity(
      id: 1,
      login: "loginclient",
      password: "pass",
      name: "Dima",
      phone: "+380959104455",
      createdDate: DateTime.now(),
      // DateTime?
      createdBy: 1,
      // int?
      lastModifiedBy: 1,
      // int?
      lastModifiedDate: DateTime.now(),
      // DateTime?
      disableDate: null,
      // DateTime?
      status: Status.ENABLED,
      organizationLinks: {
        ClientsOrganizationsEntityDto(
          id: 1,
          clientId: 1,
          organizationId: 1,
          disableDate: null,
          status: Status.ENABLED,
          createdAt: DateTime.parse("2026-08-14T14:54:45.621536"),
          createdBy: 0,
          // або null, якщо поле в DTO nullable (int?)
          lastModifiedBy: 0,
          // або null
          lastModifiedDate: DateTime.parse("2026-08-14T14:54:45.621536"),
        ),
      },
      photoPermission: true,
      source: "OLX",
      role: RoleUser.CLIENT,
    ),
  ];

  List<ChildEntity> children = [ChildEntity(
  id: 1,
  name: "Катя",
  lastName: "Мохарєва",
  secondName: "Дмитрівна",
  birthdayDate: DateTime(2021, 11, 11),
  interests: "Лунтік",
  requestForLessons: "",
  // або null, якщо тип у моделі String?
  diagnosis: "припадошна",
  clientId: 1,
  disableDate: null,
  status: Status.ENABLED,
  createdDate: DateTime.parse("2026-08-14T14:58:24.240174"),
  ),ChildEntity(
  id: 2,
  name: "Мірусінічка",
  lastName: "Сидоренко",
  secondName: "Дмитрівна",
  birthdayDate: DateTime(2021, 11, 11),
  interests: "Лунтік",
  requestForLessons: "",
  // або null, якщо тип у моделі String?
  diagnosis: "припадошна",
  clientId: 1,
  disableDate: null,
  status: Status.ENABLED,
  createdDate: DateTime.parse("2026-08-14T14:58:24.240174"),
  )];

  final ChildEntity child = ChildEntity(
    id: 2,
    name: "Міра",
    lastName: "Сидоренко",
    secondName: "Дмитрівна",
    birthdayDate: DateTime(2021, 11, 11),
    interests: "Лунтік",
    requestForLessons: "",
    // або null, якщо тип у моделі String?
    diagnosis: "припадошна",
    clientId: 1,
    disableDate: null,
    status: Status.ENABLED,
    createdDate: DateTime.parse("2026-08-14T14:58:24.240174"),
  );

  List<SourceClientResponseDto> clientsSource = [SourceClientResponseDto(apiName: "TEST", displayName: "інтернет")];

  final ScheduleResponseDto schedule = ScheduleResponseDto(
    organization: OrganizationWithAllDetailsResponseDto(
      id: 1,
      organizationName: "Office",
      organizationCity: "Харків",
      address: null,
      settingLessonsTimesList: {
        "INDIVIDUAL": SettingLessonsTimeResponseDto(
          lessonType: '',
          firstHourOfWork: TimeOfDay(hour: 09, minute: 00),
          lastHourOfWork: TimeOfDay(hour: 19, minute: 00),
          lessonDurationMinutes: 45,
          breakDurationMinutes: 15,
        ),
        "GROUP": SettingLessonsTimeResponseDto(
          lessonType: '',
          firstHourOfWork: TimeOfDay(hour: 09, minute: 00),
          lastHourOfWork: TimeOfDay(hour: 15, minute: 00),
          lessonDurationMinutes: 45,
          breakDurationMinutes: 15,
        ),
      },
      priceList: [],
      status: Status.ENABLED,
    ),
    employeesData: [
      EmployeeNameResponseDto(id: 1, lastName: "Сидоренко", name: "Діма"),
      EmployeeNameResponseDto(id: 2, lastName: "Кривонос", name: "Вероніка"),
      EmployeeNameResponseDto(id: 3, lastName: "Мохарєва", name: "Наташа"),
    ],
    schedule: {
      DateTime(2026, 3, 10): DayScheduleResponseDto(
        date: DateTime(2026, 3, 10),
        employeeIds: [1, 2],
        lessons: [
          LessonResponseDto(
            id: 2,
            lessonStatus: "DONE",
            lessonType: "GROUP",
            lessonCategory: "WINDOW",
            lessonDateTime: DateTime(2026, 9, 9, 09, 00),
            lessonEndTime: DateTime(2026, 9, 9, 09, 45),
            comments: "comments comments comments comments comments comments comments comments ",
            serviceTypeId: 1,
            organizationId: 1,
            childId: 1,
            employeeId: 1,
          ),
          LessonResponseDto(
            id: 221,
            lessonStatus: "DONE",
            lessonType: "DOUBLE",
            lessonCategory: "WINDOW",
            lessonDateTime: DateTime(2026, 9, 9, 09, 00),
            lessonEndTime: DateTime(2026, 9, 9, 09, 45),
            comments: "DOUBLE",
            serviceTypeId: 1,
            organizationId: 1,
            childId: 2,
            employeeId: 1,
          ),
          LessonResponseDto(
            id: 1,
            lessonStatus: "DONE",
            lessonType: "INDIVIDUAL",
            lessonCategory: "WINDOW",
            lessonDateTime: DateTime(2026, 9, 10, 19, 10),
            lessonEndTime: DateTime(2026, 9, 9, 19, 45),
            comments: "comments",
            serviceTypeId: 1,
            organizationId: 1,
            childId: 6,
            employeeId: 1,
          ),
          LessonResponseDto(
            id: 1,
            lessonStatus: "WAIT",
            lessonType: "INDIVIDUAL",
            lessonCategory: "WINDOW",
            lessonDateTime: DateTime(2026, 9, 9, 11, 00),
            lessonEndTime: DateTime(2026, 9, 9, 11, 45),
            comments: "comments",
            serviceTypeId: 1,
            childId: 1,
            organizationId: 1,
            employeeId: 2,
          ),
          LessonResponseDto(
            id: 2,
            lessonStatus: "WAIT",
            lessonType: "INDIVIDUAL",
            lessonCategory: "WINDOW",
            lessonDateTime: DateTime(2026, 9, 9, 10, 00),
            lessonEndTime: DateTime(2026, 9, 9, 10, 45),
            comments: "comments",
            serviceTypeId: 1,
            organizationId: 1,
            childId: 2,
            employeeId: 2,
          ),
          LessonResponseDto(
            id: 2,
            lessonStatus: "COMMENTATION",
            lessonType: "INDIVIDUAL",
            lessonCategory: "WINDOW",
            lessonDateTime: DateTime(2026, 9, 10, 08, 00),
            lessonEndTime: DateTime(2026, 9, 10, 08, 45),
            comments: "comments",
            serviceTypeId: 1,
            organizationId: 1,
            employeeId: 2,
          ),
        ],
        planningLessons: [
          PlanningLessonResponseDto(
            id: 8,
            lessonTime: TimeOfDay(hour: 09, minute: 00),
            lessonEndTime: TimeOfDay(hour: 09, minute: 45),
            lessonDayOfWeek: DayOfWeek.TUESDAY,
            lessonStatus: "WAIT",
            updatedLessonStatus: DateTime.now(),
            serviceTypeId: 1,
            lessonType: "INDIVIDUAL",
            category: "PLAN",
            organizationId: 1,
            employeeId: 2,
            childId: 2,
            comments: "comments comments comments comments comments comments comments ",
          ),
        ],
        conflictList: [
          ConflictResponseDto(
            startTime: TimeOfDay(hour: 10, minute: 00),
            employeeId: 2,
            planId: 8,
            factId: 1,
            lessonType: "INDIVIDUAL",
            message: "message",
          ),
        ],
      ),
      DateTime(2026, 3, 11): DayScheduleResponseDto(
        date: DateTime(2026, 3, 11),
        employeeIds: [1, 2, 3],
        lessons: [
          LessonResponseDto(
            id: 1,
            lessonStatus: "WAIT",
            lessonType: "INDIVIDUAL",
            lessonCategory: "WINDOW",
            lessonDateTime: DateTime(2026, 9, 9, 09, 00),
            lessonEndTime: DateTime(2026, 9, 9, 09, 45),
            comments: "comments",
            childId: 2,
            serviceTypeId: 1,
            organizationId: 1,
            employeeId: 1,
          ),
          LessonResponseDto(
            id: 3,
            lessonStatus: "CONSULTATION",
            lessonType: "INDIVIDUAL",
            lessonCategory: "WINDOW",
            lessonDateTime: DateTime(2026, 9, 9, 11, 00),
            lessonEndTime: DateTime(2026, 9, 9, 11, 45),
            comments: "comments",
            serviceTypeId: 1,
            childId: 3,
            organizationId: 1,
            employeeId: 1,
          ),
          LessonResponseDto(
            id: 2,
            lessonStatus: "WAIT",
            lessonType: "GROUP",
            lessonCategory: "WINDOW",
            lessonDateTime: DateTime(2026, 9, 9, 15, 00),
            lessonEndTime: DateTime(2026, 9, 9, 15, 45),
            comments: "comments",
            childId: 3,
            serviceTypeId: 1,
            organizationId: 1,
            employeeId: 2,
          ),
        ],
        planningLessons: [],
        conflictList: [],
      ),
    },
  );

  List<String> lessonStatuses = FieldMetadata.lessonStatusConfig.keys.toList();

  List<String> lessonCategory = ["WINDOW", "REGULAR"];

  final PlanScheduleDto planSchedule = PlanScheduleDto(
    organization: OrganizationWithAllDetailsResponseDto(
      id: 1,
      organizationName: "Office",
      organizationCity: "Харків",
      address: null,
      settingLessonsTimesList: {
        "INDIVIDUAL": SettingLessonsTimeResponseDto(
          lessonType: '',
          firstHourOfWork: TimeOfDay(hour: 09, minute: 00),
          lastHourOfWork: TimeOfDay(hour: 17, minute: 00),
          lessonDurationMinutes: 45,
          breakDurationMinutes: 15,
        ),
        "GROUP": SettingLessonsTimeResponseDto(
          lessonType: '',
          firstHourOfWork: TimeOfDay(hour: 09, minute: 00),
          lastHourOfWork: TimeOfDay(hour: 16, minute: 00),
          lessonDurationMinutes: 45,
          breakDurationMinutes: 15,
        ),
      },
      priceList: [],
      status: Status.ENABLED,
    ),
    employeesData: [
      EmployeeNameResponseDto(id: 1, lastName: "Сидоренко", name: "Діма"),
      EmployeeNameResponseDto(id: 2, lastName: "Кривонос", name: "Вероніка"),
      EmployeeNameResponseDto(id: 3, lastName: "Мохарєва", name: "Наташа"),
    ],
    schedule: [
      // --- INDIVIDUAL ---
      // ПН
      PlanningLessonResponseDto(
        id: 101,
        lessonTime: const TimeOfDay(hour: 17, minute: 00),
        lessonEndTime: const TimeOfDay(hour: 18, minute: 45),
        lessonDayOfWeek: DayOfWeek.MONDAY,
        lessonStatus: "WAIT",
        updatedLessonStatus: null,
        serviceTypeId: 1,
        lessonType: "INDIVIDUAL",
        category: "REGULAR",
        organizationId: 1,
        employeeId: 1,
        childId: 9,
        comments: "Урок на понеділок (9:00)",
      ),
      // ВТ
      PlanningLessonResponseDto(
        id: 102,
        lessonTime: const TimeOfDay(hour: 19, minute: 0),
        lessonEndTime: const TimeOfDay(hour: 19, minute: 45),
        lessonDayOfWeek: DayOfWeek.TUESDAY,
        lessonStatus: "ACTIVE",
        updatedLessonStatus: null,
        serviceTypeId: 1,
        lessonType: "INDIVIDUAL",
        category: "REGULAR",
        organizationId: 1,
        employeeId: 2,
        childId: 12,
        comments: "Урок на вівторок (10:00)",
      ),
      // СР
      PlanningLessonResponseDto(
        id: 103,
        lessonTime: const TimeOfDay(hour: 11, minute: 0),
        lessonEndTime: const TimeOfDay(hour: 11, minute: 45),
        lessonDayOfWeek: DayOfWeek.WEDNESDAY,
        lessonStatus: "WAIT",
        updatedLessonStatus: null,
        serviceTypeId: 1,
        lessonType: "INDIVIDUAL",
        category: "REGULAR",
        organizationId: 1,
        employeeId: 3,
        childId: 5,
        comments: "Урок на середу (11:00)",
      ),
      // ЧТ
      PlanningLessonResponseDto(
        id: 104,
        lessonTime: const TimeOfDay(hour: 12, minute: 0),
        lessonEndTime: const TimeOfDay(hour: 12, minute: 45),
        lessonDayOfWeek: DayOfWeek.THURSDAY,
        lessonStatus: "DONE",
        updatedLessonStatus: null,
        serviceTypeId: 1,
        lessonType: "GROUP",
        category: "REGULAR",
        organizationId: 1,
        employeeId: 1,
        childId: 7,
        comments: "Урок на четвер (12:00)",
      ),
      // ПТ
      PlanningLessonResponseDto(
        id: 105,
        lessonTime: const TimeOfDay(hour: 14, minute: 0),
        lessonEndTime: const TimeOfDay(hour: 14, minute: 45),
        lessonDayOfWeek: DayOfWeek.FRIDAY,
        lessonStatus: "WAIT",
        updatedLessonStatus: null,
        serviceTypeId: 1,
        lessonType: "INDIVIDUAL",
        category: "REGULAR",
        organizationId: 1,
        employeeId: 2,
        childId: 4,
        comments: "Урок на п'ятницю (14:00)",
      ),
      // СБ
      PlanningLessonResponseDto(
        id: 106,
        lessonTime: const TimeOfDay(hour: 15, minute: 0),
        lessonEndTime: const TimeOfDay(hour: 15, minute: 45),
        lessonDayOfWeek: DayOfWeek.SATURDAY,
        lessonStatus: "WAIT",
        updatedLessonStatus: null,
        serviceTypeId: 1,
        lessonType: "INDIVIDUAL",
        category: "REGULAR",
        organizationId: 1,
        employeeId: 3,
        childId: 8,
        comments: "Урок на суботу (15:00)",
      ),
    ],
  );


  final List<NotebookPlanScheduleRequestDto> notebookPlanItems = [
    NotebookPlanScheduleRequestDto(
      id: 1,
      childId: 101,
      organizationId: 12,
      startDate: DateTime(2026, 11, 21, 10, 0),
      endDate: DateTime(2026, 11, 21, 10, 45),
      lessonTypeList: ['INDIVIDUAL', 'GROUP'],
      serviceTypeIds: {1, 2},
      message: 'Звернути увагу на концентрацію та підготувати картки',
    ),
    NotebookPlanScheduleRequestDto(
      id: 2,
      childId: 104,
      organizationId: 12,
      startDate: DateTime(2026, 11, 21, 11, 30),
      endDate: null,
      lessonTypeList: ['INDIVIDUAL'],
      serviceTypeIds: {1},
      message: 'Перевірити виконання домашнього завдання з батьками',
    ),
  ];
}
