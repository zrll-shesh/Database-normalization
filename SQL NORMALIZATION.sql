CREATE DATABASE IF NOT EXISTS InvoiceDB;
USE InvoiceDB;

DROP TABLE IF EXISTS InvoiceDetail;
DROP TABLE IF EXISTS Invoice3NF;
DROP TABLE IF EXISTS Customer;
DROP TABLE IF EXISTS Product;
DROP TABLE IF EXISTS RawInvoice;

CREATE TABLE RawInvoice (
    invoice_number VARCHAR(20),
    invoice_date DATE,
    due_date DATE,
    customer_name VARCHAR(100),
    customer_address VARCHAR(255),
    product_name VARCHAR(100),
    qty INT,
    unit_price DECIMAL(10,2),
    amount DECIMAL(10,2)
);

CREATE TABLE Invoice1NF (
    invoice_number VARCHAR(20),
    invoice_date DATE,
    due_date DATE,
    customer_name VARCHAR(100),
    customer_address VARCHAR(255),
    product_name VARCHAR(100),
    qty INT,
    unit_price DECIMAL(10,2),
    amount DECIMAL(10,2)
);

CREATE TABLE Product (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(100),
    unit_price DECIMAL(10,2)
);

CREATE TABLE Invoice (
    invoice_id INT PRIMARY KEY AUTO_INCREMENT,
    invoice_number VARCHAR(20),
    invoice_date DATE,
    due_date DATE,
    customer_name VARCHAR(100),
    customer_address VARCHAR(255)
);

CREATE TABLE InvoiceDetail (
    detail_id INT PRIMARY KEY AUTO_INCREMENT,
    invoice_id INT,
    product_id INT,
    qty INT,
    FOREIGN KEY (invoice_id) REFERENCES Invoice(invoice_id),
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
);

CREATE TABLE Customer (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_name VARCHAR(100),
    address VARCHAR(255)
);

CREATE TABLE Invoice3NF (
    invoice_id INT PRIMARY KEY AUTO_INCREMENT,
    invoice_number VARCHAR(20),
    invoice_date DATE,
    due_date DATE,
    customer_id INT,
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);

CREATE OR REPLACE VIEW FullInvoiceView AS
SELECT
    i.invoice_number,
    i.invoice_date,
    i.due_date,
    c.customer_name,
    c.address,
    p.product_name,
    d.qty,
    p.unit_price,
    (d.qty * p.unit_price) AS amount
FROM Invoice3NF i
JOIN Customer c ON i.customer_id = c.customer_id
JOIN InvoiceDetail d ON i.invoice_id = d.invoice_id
JOIN Product p ON d.product_id = p.product_id;

CREATE OR REPLACE VIEW InvoiceSummary AS
SELECT
    i.invoice_number,
    SUM(d.qty * p.unit_price) AS Subtotal,
    ROUND(SUM(d.qty * p.unit_price) * 0.05, 2) AS SalesTax,
    ROUND(SUM(d.qty * p.unit_price) * 1.05, 2) AS Total
FROM Invoice3NF i
JOIN InvoiceDetail d ON i.invoice_id = d.invoice_id
JOIN Product p ON d.product_id = p.product_id
GROUP BY i.invoice_number;
