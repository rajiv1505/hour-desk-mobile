abstract class Routes {
  static const login = '/login';
  // Not '/': GetX treats that as the parent of every other route, so the sign-in page would be built inside the main screen.
  static const shell = '/home';
  static const conversation = '/conversation';
  static const groupInfo = '/group-info';
  static const newGroup = '/new-group';
  static const addMembers = '/add-members';
  static const imageViewer = '/image';
  static const availability = '/availability';
  static const editProfile = '/edit-profile';
  static const employeeInfo = '/employee-info';
  static const notifications = '/notifications';
  static const getApp = '/get-app';
}
