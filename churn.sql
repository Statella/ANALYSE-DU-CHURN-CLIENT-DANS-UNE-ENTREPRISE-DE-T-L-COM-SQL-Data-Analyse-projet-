# ==================================================== #
# =                                                  = #
# = CREATION DES TABLES CLIENTS, SERVICES ET FINANCE = #
# =                                                  = #
# ==================================================== #
create table clients (
	clientsID Varchar(50) PRIMARY KEY,
	genre varchar(15),
	vieux varchar(15),
	anciennete int
);

create table services (
	clientsID varchar(50),
	FOREIGN KEY(clientsID) references clients(clientsID),
    service_internet varchar(50),
    contrat varchar(50),
    service_telephonique varchar(50)
);

create table finance(
	clientsID varchar(50),
    FOREIGN KEY(clientsID) references clients(clientsID),
    facture_mensuelle decimal(10, 2),
    total_paye decimal(10,2),
    churn varchar(15)
);

-- APRES IMPORTATIONS DES DONNEES CSV DANS LES 3 TABLES --
-- VERIFICATION --
SELECT COUNT(*) FROM clients; -- compte le nombre de lignes dans la table client --
select count(*) from finance;
select count(*) from services ;

-- etape 3 : NETTOYAGE + PRÉPARATION DES DONNÉES --
-- VÉRIFIER LES VALEURS MANQUANTES --
select *
from clients
where genre is null or
	clientsID is null or
    vieux is null or
    anciennete is null ;

SELECT *
FROM finance
WHERE facture_mensuelle IS NULL
   OR total_paye IS NULL
   OR churn IS NULL;

select * from services
where service_internet is null or
	service_telephonique is null or
    contrat is null;

-- STANDARDISER LA VARIABLE CHURN --
UPDATE finance
SET churn = CASE
    WHEN churn = 'Yes' THEN 1
    ELSE 0
END
where clientsID is not null;

-- desactiver safe mode --
SET SQL_SAFE_UPDATES = 0;

-- Vérifier valeurs uniques de churn --
select distinct churn
from finance;

-- 5. Vérifier cohérence des montants --
select *
from finance where facture_mensuelle<0 or total_paye<0;

-- 6.Vérifier doublons --
SELECT clientsID, COUNT(*)
FROM finance
GROUP BY clientsID  
HAVING COUNT(*) > 1;

-- Vérification finale --
SELECT 
    COUNT(*) AS total_lignes,
    SUM(CASE WHEN churn IS NULL THEN 1 ELSE 0 END) AS null_churn
FROM finance;

-- ==================================== --
-- =                                   = --
-- = ETAPE 5 ANALYSE SQL (JOIN + KPI)  = --
-- = OBJECTIF                          = --
-- = Utiliser des JOIN                 = --
-- = Calculer des indicateurs business = --
-- = Trouver des insights              = --
-- =                                   = --
-- ===================================== --

-- 1. TAUX DE CHURN GLOBAL --
SELECT 
    AVG(churn) * 100 AS taux_churn
FROM finance;

-- 2. CHURN PAR TYPE DE CONTRAT --
SELECT 
    s.contrat,
    AVG(f.churn) * 100 AS taux_churn
FROM finance f
JOIN services s ON f.clientsID = s.clientsID
GROUP BY s.contrat;

-- 3. CHURN PAR SERVICE INTERNET --
SELECT 
    s.service_internet,
    AVG(f.churn) * 100 AS taux_churn
FROM finance f
JOIN services s ON f.clientsID = s.clientsID
GROUP BY s.service_internet;

-- 4. CHURN PAR ANCIENNETÉ --
SELECT 
    CASE 
        WHEN c.anciennete < 12 THEN 'New'
        WHEN c.anciennete BETWEEN 12 AND 36 THEN 'Medium'
        ELSE 'Old'
    END AS segment,
    AVG(f.churn) * 100 AS churn_rate
FROM clients c
JOIN finance f ON c.clientsID = f.clientsID
GROUP BY segment;

-- 5. PERTE DE REVENUS (IMPORTANT)
SELECT 
    SUM(facture_mensuelle) AS lost_revenue
FROM finance
WHERE churn = 1;

#6. CHURN PAR GENRE
SELECT 
    c.genre,
    AVG(f.churn) * 100 AS churn_rate
FROM clients c
JOIN finance f ON c.clientsID = f.clientsID
GROUP BY c.genre;

#7. TOP 10 CLIENTS QUI PAYENT LE PLUS
select 
	clientsID,
    total_paye
from finance
order by total_paye desc
limit 10;

# Le type de contrat, le nombre e clients pas contrat
select
	services.contrat,
    count(*) clientsID
from clients
join services on services.clientsID = clients.clientsID
group by services.contrat;

#e genre du client (gender)
#le taux de churn (%) pour chaque genre

select
	genre,
    AVG(finance.churn)*100 as taux_churn_genre
from clients
join finance on finance.clientsID= clients.clientsID
group by clients.genre;

#le type de service internet (service_internet)-- le revenu total généré (SUM(monthlyCharges))

select 
	service_internet,
    sum(finance.total_paye) as revenu_total_services
from services
join finance on finance.clientsID=services.clientsID
group by service_internet;