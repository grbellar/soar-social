import Foundation

struct AirportData {
    static let airports = [
        // North America - United States
        ("JFK", "KJFK", "John F. Kennedy International Airport", "New York", "United States", 40.6413, -73.7781),
        ("LAX", "KLAX", "Los Angeles International Airport", "Los Angeles", "United States", 33.9425, -118.4081),
        ("ORD", "KORD", "O'Hare International Airport", "Chicago", "United States", 41.9742, -87.9073),
        ("DFW", "KDFW", "Dallas/Fort Worth International Airport", "Dallas", "United States", 32.8998, -97.0403),
        ("DEN", "KDEN", "Denver International Airport", "Denver", "United States", 39.8561, -104.6737),
        ("ATL", "KATL", "Hartsfield-Jackson Atlanta International Airport", "Atlanta", "United States", 33.6407, -84.4277),
        ("SFO", "KSFO", "San Francisco International Airport", "San Francisco", "United States", 37.6213, -122.3790),
        ("SEA", "KSEA", "Seattle-Tacoma International Airport", "Seattle", "United States", 47.4502, -122.3088),
        ("LAS", "KLAS", "McCarran International Airport", "Las Vegas", "United States", 36.0840, -115.1537),
        ("PHX", "KPHX", "Phoenix Sky Harbor International Airport", "Phoenix", "United States", 33.4484, -112.0740),
        ("IAH", "KIAH", "George Bush Intercontinental Airport", "Houston", "United States", 29.9902, -95.3368),
        ("MIA", "KMIA", "Miami International Airport", "Miami", "United States", 25.7959, -80.2870),
        ("BOS", "KBOS", "Logan International Airport", "Boston", "United States", 42.3656, -71.0096),
        ("MSP", "KMSP", "Minneapolis-Saint Paul International Airport", "Minneapolis", "United States", 44.8848, -93.2223),
        ("DTW", "KDTW", "Detroit Metropolitan Wayne County Airport", "Detroit", "United States", 42.2162, -83.3554),
        ("ICT", "KICT", "Wichita Dwight D. Eisenhower National Airport", "Wichita", "United States", 37.6499, -97.4331),
        // Canada
        ("YYZ", "CYYZ", "Toronto Pearson International Airport", "Toronto", "Canada", 43.6777, -79.6248),
        ("YVR", "CYVR", "Vancouver International Airport", "Vancouver", "Canada", 49.1967, -123.1815),
        ("YUL", "CYUL", "Montreal-Pierre Elliott Trudeau International Airport", "Montreal", "Canada", 45.4577, -73.7497),
        ("YYC", "CYYC", "Calgary International Airport", "Calgary", "Canada", 51.1315, -114.0106),
        
        // Europe - United Kingdom
        ("LHR", "EGLL", "London Heathrow Airport", "London", "United Kingdom", 51.4700, -0.4543),
        ("LGW", "EGKK", "London Gatwick Airport", "London", "United Kingdom", 51.1537, -0.1821),
        ("STN", "EGSS", "London Stansted Airport", "London", "United Kingdom", 51.8860, 0.2389),
        ("MAN", "EGCC", "Manchester Airport", "Manchester", "United Kingdom", 53.3537, -2.2750),
        ("EDI", "EGPH", "Edinburgh Airport", "Edinburgh", "United Kingdom", 55.9520, -3.3727),
        
        // France
        ("CDG", "LFPG", "Charles de Gaulle Airport", "Paris", "France", 49.0097, 2.5479),
        ("ORY", "LFPO", "Orly Airport", "Paris", "France", 48.7233, 2.3794),
        ("NCE", "LFMN", "Nice Côte d'Azur Airport", "Nice", "France", 43.6584, 7.2158),
        
        // Germany
        ("FRA", "EDDF", "Frankfurt Airport", "Frankfurt", "Germany", 50.0379, 8.5622),
        ("MUC", "EDDM", "Munich Airport", "Munich", "Germany", 48.3537, 11.7750),
        ("TXL", "EDDT", "Berlin Tegel Airport", "Berlin", "Germany", 52.5548, 13.2876),
        ("DUS", "EDDL", "Düsseldorf Airport", "Düsseldorf", "Germany", 51.2895, 6.7668),
        
        // Netherlands
        ("AMS", "EHAM", "Amsterdam Airport Schiphol", "Amsterdam", "Netherlands", 52.3105, 4.7683),
        
        // Spain
        ("MAD", "LEMD", "Adolfo Suárez Madrid–Barajas Airport", "Madrid", "Spain", 40.4839, -3.5680),
        ("BCN", "LEBL", "Barcelona-El Prat Airport", "Barcelona", "Spain", 41.2974, 2.0833),
        
        // Italy
        ("FCO", "LIRF", "Leonardo da Vinci-Fiumicino Airport", "Rome", "Italy", 41.8003, 12.2389),
        ("MXP", "LIMC", "Milan Malpensa Airport", "Milan", "Italy", 45.6301, 8.7231),
        
        // Switzerland
        ("ZUR", "LSZH", "Zurich Airport", "Zurich", "Switzerland", 47.4647, 8.5492),
        
        // Asia - Japan
        ("NRT", "RJAA", "Narita International Airport", "Tokyo", "Japan", 35.7720, 140.3929),
        ("HND", "RJTT", "Haneda Airport", "Tokyo", "Japan", 35.5494, 139.7798),
        ("KIX", "RJBB", "Kansai International Airport", "Osaka", "Japan", 34.4347, 135.2440),
        ("CTS", "RJCC", "New Chitose Airport", "Sapporo", "Japan", 42.7752, 141.6920),
        
        // China
        ("PEK", "ZBAA", "Beijing Capital International Airport", "Beijing", "China", 40.0799, 116.6031),
        ("PVG", "ZSPD", "Shanghai Pudong International Airport", "Shanghai", "China", 31.1443, 121.8083),
        ("CAN", "ZGGG", "Guangzhou Baiyun International Airport", "Guangzhou", "China", 23.3924, 113.2988),
        ("SZX", "ZGSZ", "Shenzhen Bao'an International Airport", "Shenzhen", "China", 22.6393, 113.8109),
        
        // South Korea
        ("ICN", "RKSI", "Incheon International Airport", "Seoul", "South Korea", 37.4602, 126.4407),
        
        // Singapore
        ("SIN", "WSSS", "Singapore Changi Airport", "Singapore", "Singapore", 1.3644, 103.9915),
        
        // Thailand
        ("BKK", "VTBS", "Suvarnabhumi Airport", "Bangkok", "Thailand", 13.6900, 100.7501),
        
        // India
        ("DEL", "VIDP", "Indira Gandhi International Airport", "New Delhi", "India", 28.5562, 77.1000),
        ("BOM", "VABB", "Chhatrapati Shivaji International Airport", "Mumbai", "India", 19.0896, 72.8656),
        
        // Australia
        ("SYD", "YSSY", "Sydney Kingsford Smith Airport", "Sydney", "Australia", -33.9399, 151.1753),
        ("MEL", "YMML", "Melbourne Airport", "Melbourne", "Australia", -37.6690, 144.8410),
        ("BNE", "YBBN", "Brisbane Airport", "Brisbane", "Australia", -27.3942, 153.1218),
        ("PER", "YPPH", "Perth Airport", "Perth", "Australia", -31.9385, 115.9672),
        
        // New Zealand
        ("AKL", "NZAA", "Auckland Airport", "Auckland", "New Zealand", -37.0082, 174.7850),
        ("CHC", "NZCH", "Christchurch Airport", "Christchurch", "New Zealand", -43.4894, 172.5320),
        
        // Middle East
        ("DXB", "OMDB", "Dubai International Airport", "Dubai", "United Arab Emirates", 25.2532, 55.3657),
        ("DOH", "OTHH", "Hamad International Airport", "Doha", "Qatar", 25.2731, 51.6081),
        ("AUH", "OMAA", "Abu Dhabi International Airport", "Abu Dhabi", "United Arab Emirates", 24.4330, 54.6511),
        
        // Africa
        ("CAI", "HECA", "Cairo International Airport", "Cairo", "Egypt", 30.1219, 31.4056),
        ("JNB", "FAOR", "O.R. Tambo International Airport", "Johannesburg", "South Africa", -26.1367, 28.2411),
        ("CPT", "FACT", "Cape Town International Airport", "Cape Town", "South Africa", -33.9689, 18.6017),
        
        // South America
        ("GRU", "SBGR", "São Paulo/Guarulhos International Airport", "São Paulo", "Brazil", -23.4356, -46.4731),
        ("GIG", "SBGL", "Rio de Janeiro–Galeão International Airport", "Rio de Janeiro", "Brazil", -22.8099, -43.2505),
        ("EZE", "SAEZ", "Ezeiza International Airport", "Buenos Aires", "Argentina", -34.8222, -58.5358),
        ("SCL", "SCEL", "Santiago International Airport", "Santiago", "Chile", -33.3930, -70.7858),
        ("LIM", "SPJC", "Jorge Chávez International Airport", "Lima", "Peru", -12.0219, -77.1143),
        ("BOG", "SKBO", "El Dorado International Airport", "Bogotá", "Colombia", 4.7016, -74.1469),
        
        // Mexico
        ("MEX", "MMMX", "Mexico City International Airport", "Mexico City", "Mexico", 19.4363, -99.0721),
        ("CUN", "MMUN", "Cancún International Airport", "Cancún", "Mexico", 21.0365, -86.8770),
        ("GDL", "MMGL", "Miguel Hidalgo y Costilla Guadalajara International Airport", "Guadalajara", "Mexico", 20.5218, -103.3112),
    ]
}