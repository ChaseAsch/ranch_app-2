class BrandInfo {
  final int? id;

  // Brand Identity
  final String? brandImagePath;
  final String? brandName;
  final String? brandRegistration;
  final String? brandLocation;
  final String? brandExpiration;
  final String? registrationState;

  // Ownership
  final String? ownerName;
  final String? coOwners;

  // Ranch Info
  final String? ranchName;
  final String? mailingAddress;
  final String? ranchAddress;
  final String? city;
  final String? state;
  final String? zip;
  final String? phone;
  final String? email;

  // Notes
  final String? notes;

  // Certificate
  final String? certificateImagePath;

  const BrandInfo({
    this.id,
    this.brandImagePath,
    this.brandName,
    this.brandRegistration,
    this.brandLocation,
    this.brandExpiration,
    this.registrationState,
    this.ownerName,
    this.coOwners,
    this.ranchName,
    this.mailingAddress,
    this.ranchAddress,
    this.city,
    this.state,
    this.zip,
    this.phone,
    this.email,
    this.notes,
    this.certificateImagePath,
  });

  factory BrandInfo.fromMap(Map<String, dynamic> map) {
    return BrandInfo(
      id: map['id'] as int?,
      brandImagePath: map['brand_image_path'] as String?,
      brandName: map['brand_name'] as String?,
      brandRegistration: map['brand_registration'] as String?,
      brandLocation: map['brand_location'] as String?,
      brandExpiration: map['brand_expiration'] as String?,
      registrationState: map['registration_state'] as String?,
      ownerName: map['owner_name'] as String?,
      coOwners: map['co_owners'] as String?,
      ranchName: map['ranch_name'] as String?,
      mailingAddress: map['mailing_address'] as String?,
      ranchAddress: map['ranch_address'] as String?,
      city: map['city'] as String?,
      state: map['state'] as String?,
      zip: map['zip'] as String?,
      phone: map['phone'] as String?,
      email: map['email'] as String?,
      notes: map['notes'] as String?,
      certificateImagePath: map['certificate_image_path'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'brand_image_path': brandImagePath,
      'brand_name': brandName,
      'brand_registration': brandRegistration,
      'brand_location': brandLocation,
      'brand_expiration': brandExpiration,
      'registration_state': registrationState,
      'owner_name': ownerName,
      'co_owners': coOwners,
      'ranch_name': ranchName,
      'mailing_address': mailingAddress,
      'ranch_address': ranchAddress,
      'city': city,
      'state': state,
      'zip': zip,
      'phone': phone,
      'email': email,
      'notes': notes,
      'certificate_image_path': certificateImagePath,
    };
  }
}


