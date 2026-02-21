// HOSPITAL 

CREATE TABLE patient (
    id_patient INT AUTO_INCREMENT PRIMARY KEY,
    type_id VARCHAR(20) NOT NULL,
    id_number VARCHAR(20) NOT NULL UNIQUE,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    birth_date DATE NOT NULL,
    gender VARCHAR(10),
    phone VARCHAR(20),
    email VARCHAR(100)
);


CREATE TABLE doctor (
    id_doctor INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    specialty VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    email VARCHAR(100)
);

CREATE TABLE appointment (
    id_appointment INT AUTO_INCREMENT PRIMARY KEY,
    date_appointment DATE NOT NULL,
    status_appointment VARCHAR(30) NOT NULL,
    id_patient INT NOT NULL,
    id_doctor INT NOT NULL,

    FOREIGN KEY (id_patient) REFERENCES patient(id_patient),
    FOREIGN KEY (id_doctor) REFERENCES doctor(id_doctor)
);

CREATE TABLE diagnosis (
    id_diagnosis INT AUTO_INCREMENT PRIMARY KEY,
    description_diagnosis TEXT NOT NULL,
    diagnosis_date DATE NOT NULL,
    id_appointment INT NOT NULL,

    FOREIGN KEY (id_appointment) REFERENCES appointment(id_appointment)
);