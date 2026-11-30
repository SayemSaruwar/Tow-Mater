enum DeviceType {
  phone('Phone', 'Smartphones'),
  laptop('Laptop', 'Laptops'),
  tablet('Tablet', 'Tablets'),
  appliance('Appliance', 'Home appliances');

  const DeviceType(this.label, this.subtitle);

  final String label;
  final String subtitle;
}
