const roomsByFloor = <int, List<int>>{
  1: [100, 101, 107, 108, 109],
  2: [200, 201, 202, 203, 204, 205, 207, 208, 209],
  3: [300, 301, 302, 303, 304, 305, 306, 307, 308, 309, 311, 312, 313],
  4: [400, 401, 402, 403, 404, 405, 406, 407, 408],
};

List<int> roomsOnFloor(int floor) => roomsByFloor[floor] ?? [];

const fabBottomSpace = 80.0;