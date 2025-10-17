-- Data Cleaning in SQL --

-- Checking the Dataset

SELECT *
FROM [ServerProject1.0]..NashvilleData

-- Standardize Date Format

SELECT SaleDate, CAST(SaleDate AS DATE)
FROM [ServerProject1.0]..NashvilleData

ALTER TABLE NashvilleData
ADD SaleDateCvt DATE

UPDATE NashvilleData
SET SaleDateCvt = CAST(SaleDate AS DATE)

SELECT SaleDateCvt
FROM [ServerProject1.0]..NashvilleData

-- Populate Property Address Data

SELECT PropertyAddress
FROM [ServerProject1.0]..NashvilleData

SELECT a.ParcelID, a.PropertyAddress, b.ParcelID, b.PropertyAddress
FROM [ServerProject1.0]..NashvilleData a
JOIN [ServerProject1.0]..NashvilleData b
	ON a.ParcelID = b.ParcelID
	AND a.[UniqueID ] <> b.[UniqueID ]
WHERE a.PropertyAddress IS NULL

UPDATE a
SET PropertyAddress = ISNULL(a.PropertyAddress, b.PropertyAddress)
FROM [ServerProject1.0]..NashvilleData a
JOIN [ServerProject1.0]..NashvilleData b
	ON a.ParcelID = b.ParcelID
	AND a.[UniqueID ] <> b.[UniqueID ]
WHERE a.PropertyAddress IS NULL

-- Breaking Property Adress Data into Different Columns (Address, City, State)

SELECT PropertyAddress,
SUBSTRING(PropertyAddress, 1, CHARINDEX(',',PropertyAddress) -1 ) AS Address,
SUBSTRING(PropertyAddress, CHARINDEX(',',PropertyAddress) +1, LEN(PropertyAddress)) AS City
FROM [ServerProject1.0]..NashvilleData

ALTER TABLE NashvilleData
ADD SplitAddress NVARCHAR(255)

UPDATE NashvilleData
SET SplitAddress = SUBSTRING(PropertyAddress, 1, CHARINDEX(',',PropertyAddress) -1 )

ALTER TABLE NashvilleData
ADD SplitCity NVARCHAR(255)

UPDATE NashvilleData
SET SplitCity = SUBSTRING(PropertyAddress, CHARINDEX(',',PropertyAddress) +1, LEN(PropertyAddress))

SELECT *
FROM [ServerProject1.0]..NashvilleData

-- -- Breaking Owner Adress Data into Different Columns (Address, City, State)

SELECT OwnerAddress
FROM [ServerProject1.0]..NashvilleData

SELECT OwnerAddress,
PARSENAME(REPLACE(OwnerAddress, ',', '.'), 3),
PARSENAME(REPLACE(OwnerAddress, ',', '.'), 2),
PARSENAME(REPLACE(OwnerAddress, ',', '.'), 1)
FROM [ServerProject1.0]..NashvilleData

ALTER TABLE NashvilleData
ADD OwnerSplitAddress NVARCHAR(255)

UPDATE NashvilleData
SET OwnerSplitAddress = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 3)

ALTER TABLE NashvilleData
ADD OwnerSplitCity NVARCHAR(255)

UPDATE NashvilleData
SET OwnerSplitCity = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 2)

ALTER TABLE NashvilleData
ADD OwnerSplitState NVARCHAR(255)

UPDATE NashvilleData
SET OwnerSplitState = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 1)

SELECT *
FROM [ServerProject1.0]..NashvilleData

-- Changing Y and N to Yes and No in 'SoldAsVacant' column

SELECT SoldAsVacant,
CASE WHEN SoldAsVacant = 'Y' THEN 'Yes'
	 WHEN SoldAsVacant = 'N' THEN 'No'
	 ELSE SoldAsVacant END
FROM [ServerProject1.0]..NashvilleData

UPDATE NashvilleData
SET SoldAsVacant = CASE WHEN SoldAsVacant = 'Y' THEN 'Yes'
	 WHEN SoldAsVacant = 'N' THEN 'No'
	 ELSE SoldAsVacant END

-- Removing Duplicates

WITH row_num AS 
(SELECT *, ROW_NUMBER()
OVER(PARTITION BY ParcelId, PropertyAddress, SalePrice, SaleDate, LegalReference
			ORDER BY UniqueId) AS rn
FROM [ServerProject1.0]..NashvilleData)

DELETE 
FROM row_num
WHERE rn > 1


-- Delete Unused Columns

SELECT *
FROM [ServerProject1.0]..NashvilleData

ALTER TABLE [ServerProject1.0]..NashvilleData
DROP COLUMN PropertyAddress, SaleDate, OwnerAddress, TaxDistrict




