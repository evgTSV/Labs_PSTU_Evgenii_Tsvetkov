#include <iostream>
#include <string>
#include <vector>

// Task: describe an apartment with a structure (price, floor, area,
// street) and find apartments for a buyer. The reference task searches
// for an exact price; here the buyer gives a budget and a floor range,
// and the program prints every suitable apartment and the cheapest one.
struct Apartment {
    int price;
    int floor;
    double area;
    std::string street;
};

bool readApartment(Apartment& ap) {
    std::cout << "Price, floor, area: " << std::endl;
    if (!(std::cin >> ap.price >> ap.floor >> ap.area)) return false;
    std::cout << "Street and house: " << std::endl;
    std::getline(std::cin >> std::ws, ap.street);
    return true;
}

void print(const Apartment& ap) {
    std::cout << "  " << ap.street << ", floor " << ap.floor << ", "
              << ap.area << " m2, price " << ap.price << '\n';
}

int main() {
    int count;
    std::cout << "Number of apartments: " << std::endl;
    if (!(std::cin >> count) || count < 1) {
        std::cerr << "Expected a positive number.\n";
        return 1;
    }
    std::vector<Apartment> list(count);
    for (Apartment& ap : list) {
        if (!readApartment(ap)) {
            std::cerr << "Wrong apartment data.\n";
            return 1;
        }
    }
    int budget, lowFloor, highFloor;
    std::cout << "Budget, lowest and highest floor: " << std::endl;
    if (!(std::cin >> budget >> lowFloor >> highFloor)) {
        std::cerr << "Wrong search data.\n";
        return 1;
    }
    int best = -1;
    std::cout << "Suitable apartments:\n";
    for (int i = 0; i < count; ++i) {
        const Apartment& ap = list[i];
        bool fits = ap.price <= budget && ap.floor >= lowFloor
                    && ap.floor <= highFloor;
        if (fits) {
            print(ap);
            if (best == -1 || ap.price < list[best].price) best = i;
        }
    }
    if (best == -1) {
        std::cout << "  nothing found\n";
    } else {
        std::cout << "The cheapest one:\n";
        print(list[best]);
    }
    return 0;
}
