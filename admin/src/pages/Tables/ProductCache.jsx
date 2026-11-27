import PageBreadcrumb from "../../components/common/PageBreadCrumb";
import PageMeta from "../../components/common/PageMeta";
import ProductCache from "../../components/tables/ProductCache";

export default function ProductCacheTables() {
  return (
    <>
      <PageMeta
        title="Kho mã vạch AI"
        description="Quản lý cache dữ liệu mã vạch sản phẩm"
      />
      <PageBreadcrumb pageTitle="Kho mã vạch AI" />
      <div className="space-y-6">
        <ProductCache />
      </div>
    </>
  );
}
