/*

Cleaning Data in SQL Queries.

*/

select *
from PortfolioProject.dbo.NashvilleHousing

------------------------------------------------------------------------------------------------------

--Standardize date format.

select saledateconverted, convert(Date, SaleDate)
from PortfolioProject.dbo.NashvilleHousing

Update NashvilleHousing
SET SaleDate = convert(Date, SaleDate)

alter table NashvilleHousing
add saledateconverted Date;

Update NashvilleHousing
SET saledateconverted = convert(Date, SaleDate)

-------------------------------------------------------------------------------------------------------

--populate property address data

select *
from PortfolioProject.dbo.NashvilleHousing
--where PropertyAddress is null
order by ParcelID

select a.ParcelID, a.PropertyAddress, b.ParcelID, b.PropertyAddress,
isnull(a.PropertyAddress, b.PropertyAddress)
from PortfolioProject.dbo.NashvilleHousing a
join PortfolioProject.dbo.NashvilleHousing b
on a.ParcelID = b.ParcelID and a.[UniqueID ] <> b.[UniqueID ]
where a.PropertyAddress is null

Update a
SET PropertyAddress = isnull(a.PropertyAddress, b.PropertyAddress)
from PortfolioProject.dbo.NashvilleHousing a
join PortfolioProject.dbo.NashvilleHousing b
on a.ParcelID = b.ParcelID and a.[UniqueID ] <> b.[UniqueID ]
where a.PropertyAddress is null

---------------------------------------------------------------------------------------------------------------------

--Breaking out Address into individual columns(Address, City, State)

--using substring to split address

select PropertyAddress
from PortfolioProject.dbo.NashvilleHousing

select
substring(PropertyAddress, 1, CHARINDEX(',', PropertyAddress) -1) 
as Address, substring(PropertyAddress, CHARINDEX(',', PropertyAddress) 
+ 1, len(PropertyAddress)) as Address
from PortfolioProject.dbo.NashvilleHousing

alter table NashvilleHousing
add PropertySplitAddress Nvarchar(255);

Update NashvilleHousing
SET PropertySplitAddress = substring(PropertyAddress, 1, CHARINDEX(',', PropertyAddress) -1)

alter table NashvilleHousing
add PropertySplitCity Nvarchar(255);

Update NashvilleHousing
SET PropertySplitCity = substring(PropertyAddress, CHARINDEX(',', PropertyAddress) 
+ 1, len(PropertyAddress))

select *
from PortfolioProject.dbo.NashvilleHousing

--using parsename to split address

select OwnerAddress
from PortfolioProject.dbo.NashvilleHousing

select
PARSENAME(replace(OwnerAddress,',','.') ,3),
PARSENAME(replace(OwnerAddress,',','.') ,2),
PARSENAME(replace(OwnerAddress,',','.') ,1)
from PortfolioProject.dbo.NashvilleHousing

alter table NashvilleHousing
add OwnerSplitAddress Nvarchar(255);

Update NashvilleHousing
SET OwnerSplitAddress = PARSENAME(replace(OwnerAddress,',','.') ,3)

alter table NashvilleHousing
add OwnerSplitCity Nvarchar(255);

Update NashvilleHousing
SET OwnerSplitCity = PARSENAME(replace(OwnerAddress,',','.') ,2)

alter table NashvilleHousing
add OwnerSplitState Nvarchar(255);

Update NashvilleHousing
SET OwnerSplitState = PARSENAME(replace(OwnerAddress,',','.') ,1)

------------------------------------------------------------------------------------------------

--Change Y and N to Yes and No in "Sold as Vacan" feild.

select distinct(SoldAsVacant), count(SoldAsVacant)
from PortfolioProject.dbo.NashvilleHousing
group by SoldAsVacant
order by 2

select SoldAsVacant,
case when SoldAsVacant = 'Y' then 'Yes'
	when SoldAsVacant = 'N' then 'No'
	else SoldAsVacant
	end
from PortfolioProject.dbo.NashvilleHousing

Update NashvilleHousing
SET SoldAsVacant = case when SoldAsVacant = 'Y' then 'Yes'
	when SoldAsVacant = 'N' then 'No'
	else SoldAsVacant
	end
from PortfolioProject.dbo.NashvilleHousing

-----------------------------------------------------------------------------------------------

--Remove Duplicates
with RowNumCTE AS(
select *,
ROW_NUMBER() OVER(
partition by ParcelID,
PropertyAddress,
SalePrice,
SaleDate,
LegalReference
order by UniqueID) as row_num
from PortfolioProject.dbo.NashvilleHousing
--order by ParcelID
)
select *
from RowNumCTE
where row_num > 1
--order by PropertyAddress

-----------------------------------------------------------------------------------------------

--Delete Unused Columns

select *
from PortfolioProject.dbo.NashvilleHousing

Alter table PortfolioProject.dbo.NashvilleHousing
drop column OwnerAddress, TaxDistrict, PropertyAddress

Alter table PortfolioProject.dbo.NashvilleHousing
drop column SaleDate







