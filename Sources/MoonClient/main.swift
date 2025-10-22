import Moon

@MoAction
enum Action {
    case test1
    case test2(String)
    case test3(gg: String)
    case test4(String, Int)
    case test5(g1: String, g2: Int)
    case test6(String, g2: Int)
}

import Combine

@MoViewModel
class ViewModel {
    
    @MoAction
    enum Action2 {
        case test1
        case test2(String)
        case test3(gg: String)
        case test4(String, Int)
        case test5(g1: String, g2: Int)
        case test6(String, g2: Int)
    }
}
