import 'package:admin/src/modules/common/custom_dropdown_button2/custom_dropdown_button2.dart';
import 'package:admin/src/modules/common/image_module/file_upload_module.dart';
import 'package:admin/src/modules/common/image_module/file_upload_mode.dart';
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
  AddVehiclePage({super.key, this.vehicle});

  Vehicle? vehicle;

  @override
  Widget build(BuildContext context) {
    return VehicleFormView(vehicle: vehicle);
  }

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.instance.get<AddVehicleBloc>(param1: null)
        ..add(vehicle != null
            ? AddVehicleEvent.loadVehicle(vehicle!)
            : AddVehicleEvent.started()),
      child: this, // this as the child Important!
    );
  }
}

class VehicleFormView extends StatelessWidget with LogMixin {
  VehicleFormView({super.key, this.vehicle});

  Vehicle? vehicle;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<AddVehicleBloc, AddVehicleState>(
        listener: (context, state) {
          if (state.errorMessage.isNotEmpty == true) {
            errorToast(context,
                errorTitle: "Error", errorDescription: state.errorMessage);
          }
          if (state.isSuccess) {
            successToast(context,
                title: "",
                description: vehicle != null
                    ? "Vehicle information updated successfully"
                    : "Vehicle information saved successfully");
            context.router.back();
          }
        },
        buildWhen: (previous, current) =>
            previous.isSubmitting != current.isSubmitting ||
            previous.isLoading != current.isLoading ||
            previous.isSuccess != current.isSuccess ||
            previous.vehicle != current.vehicle ||
            previous.vehicle.id != current.vehicle.id,
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image and title section
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(75),
                        child: _buildVehicleImage(state),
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
                            FileUploadModule(
                              mode: FileUploadMode.documentUpload,
                              title: 'Bus Documents',
                              allowedExtensions: const [
                                'jpg',
                                'jpeg',
                                'png',
                                'pdf',
                                'doc',
                                'docx'
                              ],
                              maxFileSizeInMB: 10,
                              allowMultiple: true,
                              maxFiles: 5,
                              onFilesSelected: (files) {
                                // Handle selected XFile objects for document mode
                                context.read<AddVehicleBloc>().add(
                                    AddVehicleEvent.documentsSelected(files));
                              },
                            ),

                            const SizedBox(height: 24),

                            // Buttons
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                OutlinedButton(
                                  onPressed: () {
                                    // Handle cancel
                                    context.router.maybePop();
                                  },
                                  child: const Text('Cancel'),
                                ),
                                const SizedBox(width: 16),
                                ElevatedButton(
                                  onPressed: state.isSubmitting
                                      ? null
                                      : () {
                                          if (_formKey.currentState
                                                  ?.validate() ??
                                              false) {
                                            context.read<AddVehicleBloc>().add(
                                                const AddVehicleEvent
                                                    .submitted());
                                          } else {
                                            errorToast(context,
                                                errorTitle: "Error",
                                                errorDescription:
                                                    "Please fill all required fields.");
                                          }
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
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildVehicleImage(AddVehicleState state) {
    // Try to get the thumbnail from vehiclePhotoUrls first
    String? imageUrl;
    
    if (state.vehicle.vehiclePhotoUrls != null && state.vehicle.vehiclePhotoUrls!.isNotEmpty) {
      // Try to get thumbnail URL, fallback to any available image
      imageUrl = state.vehicle.vehiclePhotoUrls!['original'] ??
                 state.vehicle.vehiclePhotoUrls!['medium'] ?? 
                 state.vehicle.vehiclePhotoUrls!['thumb'] ??
                 state.vehicle.vehiclePhotoUrls!.values.first;
    } else if (state.vehicle.imageUrl != null && state.vehicle.imageUrl!.isNotEmpty) {
      // Fallback to imageUrl field
      imageUrl = state.vehicle.imageUrl;
    }

    if (imageUrl != null && imageUrl.isNotEmpty) {
      logD("image Url $imageUrl");
      return Image.network(
        imageUrl,
        // "https://png.pngtree.com/png-vector/20250701/ourmid/pngtree-modern-cargo-van-in-sleek-white-finish-with-shadowed-lighting-detailed-png-image_16593696.webp",
        width: 150,
        height: 150,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(75),
            ),
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          // Show default bus image if network image fails to load
          logE("image Load Error $error StackTrace : - $stackTrace" );
          return Assets.images.bus.image(
            width: 150,
            height: 150,
            fit: BoxFit.cover,
          );
        },
      );
    } else {
      // Show default bus image when no vehicle image is available
      return Assets.images.bus.image(
        width: 150,
        height: 150,
        fit: BoxFit.cover,
      );
    }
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
              controller: state.controllers['numberPlate'],
              autoValidateMode: AutovalidateMode.onUserInteraction,
              textInputFormatter: [
                UpperCaseTextFormatter(),
                FilteringTextInputFormatter.allow(RegExp(r'[A-Z0-9 -]')),
                LicensePlateFormatter(),
              ],
              onChanged: (value) {
                context
                    .read<AddVehicleBloc>()
                    .add(AddVehicleEvent.numberPlateChanged(value ?? ""));
              },
              validator: (value) => state.validationManager.validateField(
                  'numberPlate', value,
                  clearErrorOnValidation: true),
            ),
            // Bus Model & Type
            CustomDropdownButton2<VehicleType>(
              dropdownItems: VehicleType.values,
              hint: 'Select an Bus Model Or Type',
              label: 'Vehicle Type',
              errorMessage: state.validationManager.validateField(
                  'vehicleType',
                  state.vehicle.vehicleType == VehicleType.none
                      ? null
                      : state.vehicle.vehicleType.toString(),
                  clearErrorOnValidation: true),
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
            ),

            TextFieldWithLabel(
              label: 'Model',
              controller: state.controllers['model'],
              autoValidateMode: AutovalidateMode.onUserInteraction,
              keyboardType: TextInputType.text,
              onChanged: (value) {
                if (value != null) {
                  context
                      .read<AddVehicleBloc>()
                      .add(AddVehicleEvent.modelChanged(value));
                }
              },
              validator: (value) =>
                  state.validationManager.validateField('model', value),
            ),
            // Seating Capacity
            TextFieldWithLabel(
              label: 'Seating Capacity',
              controller: state.controllers['capacity'],
              autoValidateMode: AutovalidateMode.onUserInteraction,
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
              validator: (value) =>
                  state.validationManager.validateField('capacity', value),
            ),
            // Assigned Driver - Search Field

            SizedBox(
              width: fieldWidth(context.isDesktop),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ApiSearchDropdown<Driver>(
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
                  // Show validation error for driver
                  if (state.validationManager.validateField('driverId',
                      state.vehicle.driver?.id.toString()) != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4, left: 12),
                      child: Text(
                        state.validationManager.validateField('driverId',
                            state.vehicle.driver?.id.toString())!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(
              width: fieldWidth(context.isDesktop),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ApiSearchDropdown<Attendee>(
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
                  // Show validation error for attendee
                  if (state.validationManager.validateField('attendeeId',
                          state.vehicle.attendee?.id?.toString()) !=
                      null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4, left: 12),
                      child: Text(
                        state.validationManager.validateField('attendeeId',
                            state.vehicle.attendee?.id?.toString())!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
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
              controller: state.controllers['parkingLocation'],
              autoValidateMode: AutovalidateMode.onUserInteraction,
              onChanged: (value) {
                if (value != null) {
                  context
                      .read<AddVehicleBloc>()
                      .add(AddVehicleEvent.parkingLocationChanged(value));
                }
              },
              validator: (value) => state.validationManager
                  .validateField('parkingLocation', value),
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
              controller: state.controllers['note'],
              autoValidateMode: AutovalidateMode.onUserInteraction,
              onChanged: (value) {
                if (value != null) {
                  context
                      .read<AddVehicleBloc>()
                      .add(AddVehicleEvent.noteChanged(value));
                }
              },
              validator: (value) =>
                  state.validationManager.validateField('note', value),
            ),
          ],
        );
      },
    );
  }
}
