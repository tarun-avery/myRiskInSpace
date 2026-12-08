struct StarSystem {
  let name: String
  let bonus: Int
  let image: String
}

struct Sector {
  let id: Int
  let name: String
  let system: Int
  let x: Double
  let y: Double
}

struct JumpLane {
  let from: Int
  let to: Int
}

enum SpaceMap {
  static let systemRowSpacing = 3.52
  static let systems = [
    StarSystem(name: "Helios", bonus: 2, image: "sun"),
    StarSystem(name: "Selene", bonus: 2, image: "moon"),
    StarSystem(name: "Nimbus", bonus: 7, image: "navyClouds"),
    StarSystem(name: "Neptune", bonus: 5, image: "neptune"),
    StarSystem(name: "Vela", bonus: 5, image: "nasaSeaBlue"),
    StarSystem(name: "Cygnus", bonus: 3, image: "navyClouds"),
  ]

  private static let systemCodes = ["H", "S", "N", "T", "V", "C"]
  private static let positions = [
    (0.0, 1.0), (0.85, 0.0), (2.05, 0.0), (1.05, 1.0),
    (2.18, 1.0), (0.42, 2.0), (1.70, 2.0),
  ]

  static let sectors: [Sector] = systems.indices.flatMap { system in
    positions.enumerated().map { offset, point in
      Sector(
        id: system * positions.count + offset,
        name: "\(systemCodes[system])\(offset + 1)",
        system: system,
        x: point.0 + Double(system % 2) * 3.4,
        y: point.1 + Double(system / 2) * systemRowSpacing
      )
    }
  }

  static let lanes: [JumpLane] = {
    let internalLanes = [
      (0, 1), (0, 3), (0, 5), (1, 2), (1, 3), (2, 4),
      (3, 4), (3, 5), (3, 6), (4, 6), (5, 6),
    ]
    let betweenSystems = [
      (4, 7), (2, 8), (6, 16), (5, 15),
      (13, 23), (18, 21), (20, 22), (20, 30),
      (19, 29), (27, 37), (32, 35), (34, 38),
    ]
    var lanes = systems.indices.flatMap { system in
      internalLanes.map { from, to in
        JumpLane(from: system * positions.count + from, to: system * positions.count + to)
      }
    }
    lanes += betweenSystems.map { JumpLane(from: $0.0, to: $0.1) }
    return lanes
  }()

  static let neighbours: [[Int]] = {
    var result = Array(repeating: [Int](), count: sectors.count)
    for lane in lanes {
      result[lane.from].append(lane.to)
      result[lane.to].append(lane.from)
    }
    return result
  }()
}
