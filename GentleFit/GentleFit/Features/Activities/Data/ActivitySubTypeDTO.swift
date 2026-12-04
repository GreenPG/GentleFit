//
//  ActivitySubTypeDTO.swift
//  GentleFit
//
//  Created by Apprenant76 on 04/12/2026.
//

import Foundation

struct ActivitySubTypeDTO: Decodable {
    var id: UUID
    var name: String
    var activityTypeID: UUID
}

extension ActivitySubTypeDTO {
    func toOption() -> ActivityTypeOption {
        ActivityTypeOption(id: id, name: name)
    }
}
