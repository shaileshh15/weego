import 'package:admin/src/modules/common/custom_dropdown_button2/custom_dropdown_button2.dart';
import 'package:admin/src/modules/common/image_module/file_upload_module.dart';
import 'package:admin/src/modules/common/search_dropdown/api_search_dropdown.dart';
import 'package:admin/src/modules/students/add_student/validator.dart';
import 'package:admin/src/resource/generated/assets.gen.dart';
import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:shared/shared.dart';

import 'add_vehicle_bloc.dart';

@RoutePage()
class AddVehiclePage extends StatelessWidget
    with LogMixin
    implements AutoRouteWrapper {
  const AddVehiclePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const VehicleFormView();
  }

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.instance.get<AddVehicleBloc>(param1: null)
        ..add(AddVehicleEvent.started()),
      child: this, // this as the child Important!
    );
  }
}

class VehicleFormView extends StatelessWidget {
  const VehicleFormView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<AddVehicleBloc, AddVehicleState>(
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image and title section
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(75),
                      child: Assets.images.bus.image(
                        width: 150,
                        height: 150,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Vehicle Information',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Start of form fields in responsive layout
                          FormFieldsSection(),
                          const SizedBox(height: 24),
                          // Bus Documents section
                          const Text(
                            'Bus Documents',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),

                          FileUploadModule(
                            uploadEndpoint: "",
                            title: 'Upload Bus Documents',
                            onFileUploaded: (url) {
                              context
                                  .read<AddVehicleBloc>()
                                  .add(AddVehicleEvent.imageUploaded(url));
                            },
                            currentImageUrl: state.vehicle.imageUrl,
                            //isUploading: false,
                          ),

                          const SizedBox(height: 24),

                          // Buttons
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              OutlinedButton(
                                onPressed: () {
                                  // Handle cancel
                                  Navigator.of(context).pop();
                                },
                                child: const Text('Cancel'),
                              ),
                              const SizedBox(width: 16),
                              ElevatedButton(
                                onPressed: state.isSubmitting
                                    ? null
                                    : () {
                                        context.read<AddVehicleBloc>().add(
                                            const AddVehicleEvent.submitted());
                                      },
                                child: state.isSubmitting
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                  Colors.white),
                                        ),
                                      )
                                    : const Text(
                                        'Save',
                                        style: TextStyle(color: Colors.white),
                                      ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                if (state.errorMessage.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(
                      state.errorMessage,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class FormFieldsSection extends StatelessWidget with Validator, LogMixin {
  FormFieldsSection({super.key});

  //final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  SearchController searchController = SearchController();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AddVehicleBloc, AddVehicleState>(
      builder: (context, state) {
        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            // Vehicle Number
            // TextFieldWithLabel(
            //   label: 'Vehicle Number',
            //   placeholder: 'Enter Vehicle Number',
            //   errorText: state.validationErrors['vehicleNumber'],
            //   onChanged: (value) {
            //     context
            //         .read<AddVehicleBloc>()
            //         .add(AddVehicleEvent.vehicleNumberChanged(value ?? ""));
            //   },
            //   value: state.vehicle.vehicleNumber,
            //   // validator: (value) => validateIsEmpty(value, "Vehicle Number"),
            // ),
            // License Plate (Number Plate)
            TextFieldWithLabel(
              label: 'License Plate',
              placeholder: 'e.g. MH 12 AB 1234',
              errorText: state.validationErrors['numberPlate'],
              textInputFormatter: [
                FilteringTextInputFormatter.allow(RegExp(r'[A-Z0-9 -]')),
                LicensePlateFormatter(),
              ],
              onChanged: (value) {
                context
                    .read<AddVehicleBloc>()
                    .add(AddVehicleEvent.numberPlateChanged(value ?? ""));
              },
              value: state.vehicle.numberPlate,
              //validator: (value) => validateIsEmpty(value, "Vehicle Number"),
            ),
            // Bus Model & Type
            CustomDropdownButton2<VehicleType>(
              dropdownItems: VehicleType.values,
              hint: 'Select an Bus Model Or Type',
              label: 'Vehicle Type',
              errorMessage: state.validationErrors['vehicleType'],
              itemLabelGenerator: (item) => item.name.toTitleCase,
              // prefixIcon: const Icon(Icons.category),
              // isSearchable: true,
              onChanged: (selectedItem) {
                if (selectedItem != null) {
                  context
                      .read<AddVehicleBloc>()
                      .add(AddVehicleEvent.vehicleTypeChanged(selectedItem));
                }
              },
              value: state.vehicle.vehicleType,
              // validator: (value) {
              //   logE("value $value");
              //   if (value == null) {
              //     return state.validationErrors['vehicleType'];
              //   }
              //   return null;
              // },
            ),

            TextFieldWithLabel(
              label: 'Model',
              errorText: state.validationErrors['model'],
              keyboardType: TextInputType.text,
              onChanged: (value) {
                if (value != null) {
                  context
                      .read<AddVehicleBloc>()
                      .add(AddVehicleEvent.modelChanged(value));
                }
              },
              value: state.vehicle.model,
            ),
            // Seating Capacity
            TextFieldWithLabel(
              label: 'Seating Capacity',
              errorText: state.validationErrors['capacity'],
              keyboardType: TextInputType.number,
              textInputFormatter: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
              ],
              onChanged: (value) {
                if (value != null) {
                  context
                      .read<AddVehicleBloc>()
                      .add(AddVehicleEvent.capacityChanged(value));
                }
              },
            ),
            // Assigned Driver - Search Field

            SizedBox(
              width: fieldWidth(context.isDesktop),
              child: ApiSearchDropdown<Driver>(
                label: 'Driver',
                hint: 'Search a Driver',
                suggestions: state.driverSuggestions,
                isLoading: state.isSearchingDrivers,
                //searchController: searchController,
                displayStringForOption: (Driver driver) =>
                    '${driver.fullName} (${driver.email})',
                selectedItem: state.vehicle.driver,
                onSelected: (Driver driver) {
                  context
                      .read<AddVehicleBloc>()
                      .add(AddVehicleEvent.driverSelected(driver));
                },
                onSearchChanged: (String query) {
                  context
                      .read<AddVehicleBloc>()
                      .add(AddVehicleEvent.driverSearched(query));
                },
              ),
            ),
            SizedBox(
              width: fieldWidth(context.isDesktop),
              child: ApiSearchDropdown<Attendee>(
                label: 'Attendee',
                hint: 'Search a Attendee',
                suggestions: state.attendeeSuggestions,
                isLoading: state.isSearchingAttendees,
                //searchController: searchController,
                displayStringForOption: (Attendee attendee) =>
                    '${attendee.fullName} (${attendee.email})',
                selectedItem: state.vehicle.attendee,
                onSelected: (Attendee attendee) {
                  context
                      .read<AddVehicleBloc>()
                      .add(AddVehicleEvent.attendeeSelected(attendee));
                },
                onSearchChanged: (String query) {
                  context
                      .read<AddVehicleBloc>()
                      .add(AddVehicleEvent.attendeeSearched(query));
                },
              ),
            ),
            // SizedBox(
            //   width: fieldWidth(context.isDesktop),
            //   child: Column(
            //     crossAxisAlignment: CrossAxisAlignment.start,
            //     children: [
            //       TextFormField(
            //         initialValue: state.vehicle.driver?.fullName,
            //         decoration: InputDecoration(
            //           labelText: 'Assigned Driver',
            //           errorText: state.validationErrors['driverId'],
            //           border: OutlineInputBorder(
            //             borderRadius: BorderRadius.circular(8),
            //           ),
            //           suffixIcon: state.isSearchingDrivers
            //               ? const SizedBox(
            //             width: 20,
            //             height: 20,
            //             child: Padding(
            //               padding: EdgeInsets.all(8.0),
            //               child:
            //               CircularProgressIndicator(strokeWidth: 2),
            //             ),
            //           )
            //               : const Icon(Icons.search),
            //         ),
            //         onChanged: (value) {
            //           logD("value $value");
            //           context
            //               .read<AddVehicleBloc>()
            //               .add(AddVehicleEvent.driverSearched(value));
            //         },
            //
            //       ),
            //       if (state.driverSuggestions.isNotEmpty)
            //         Container(
            //           margin: const EdgeInsets.only(top: 4),
            //           decoration: BoxDecoration(
            //             border: Border.all(color: Colors.grey.shade300),
            //             borderRadius: BorderRadius.circular(8),
            //           ),
            //           child: Column(
            //             crossAxisAlignment: CrossAxisAlignment.start,
            //             children: state.driverSuggestions.map((driver) {
            //               return InkWell(
            //                 onTap: () {
            //                   logD("driver $driver");
            //                   context
            //                       .read<AddVehicleBloc>()
            //                       .add(AddVehicleEvent.driverSelected(driver));
            //                 },
            //                 child: Container(
            //                   width: double.infinity,
            //                   padding: const EdgeInsets.symmetric(
            //                       vertical: 8, horizontal: 16),
            //                   child: Text(driver.fullName),
            //                 ),
            //               );
            //             }).toList(),
            //           ),
            //         ),
            //     ],
            //   ),
            // ),

            // Parking Location
            TextFieldWithLabel(
              isExpanded: true,
              label: 'Parking Location (Address - GPS Mapped)',
              onChanged: (value) {
                if (value != null) {
                  context
                      .read<AddVehicleBloc>()
                      .add(AddVehicleEvent.parkingLocationChanged(value));
                }
              },
            ),
            // Fuel Type
            CustomDropdownButton2<FuelType>(
              dropdownItems: FuelType.values,
              hint: 'Select an Fuel Type',
              label: 'Fuel Type',
              itemLabelGenerator: (item) => item.name.toTitleCase,
              // prefixIcon: const Icon(Icons.category),
              // isSearchable: true,
              onChanged: (selectedItem) {
                if (selectedItem != null) {
                  context
                      .read<AddVehicleBloc>()
                      .add(AddVehicleEvent.fuelTypeChanged(selectedItem));
                }
              },
              value: state.vehicle.fuelType,
            ),

            // Status
            CustomDropdownButton2<VehicleStatus>(
              dropdownItems: VehicleStatus.values,
              hint: 'Select an Status',
              label: 'Status',
              itemLabelGenerator: (item) => item.name.toTitleCase,
              // prefixIcon: const Icon(Icons.category),
              // isSearchable: true,
              onChanged: (selectedItem) {
                if (selectedItem != null) {
                  context
                      .read<AddVehicleBloc>()
                      .add(AddVehicleEvent.statusChanged(selectedItem));
                }
              },
              value: state.vehicle.status,
            ),

            // Note
            TextFieldWithLabel(
              isExpanded: true,
              label: "Note",
              maxLines: 3,
              onChanged: (value) {
                if (value != null) {
                  context
                      .read<AddVehicleBloc>()
                      .add(AddVehicleEvent.noteChanged(value));
                }
              },
            ),
          ],
        );
      },
    );
  }
}
