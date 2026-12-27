import polars as pl


def clean_orders(path: str) -> pl.DataFrame:
    df = pl.read_csv(path)
    return df.with_columns(
        pl.col("order_date").str.to_date(strict=False),
        pl.col("required_date").str.to_date(strict=False),
        pl.col("shipped_date").str.to_date(strict=False),
    ).unique(subset=["order_id"], keep="first")


def clean_order_details(path: str) -> pl.DataFrame:
    df = pl.read_csv(path)
    return (
        df.with_columns(
            pl.col("unit_price").cast(pl.Float64),
            pl.col("quantity").cast(pl.Int64),
            pl.col("discount").cast(pl.Float64),
        )
        .drop_nulls(subset=["order_id", "product_id"])
        .unique()
    )


if __name__ == "__main__":
    orders = clean_orders("northwind_orders.csv")
    details = clean_order_details("northwind_order_details.csv")
    orders.write_csv("orders_mysql.csv")
    details.write_csv("order_details_mysql.csv")
