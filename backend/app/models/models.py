
from datetime import datetime, timezone
from decimal import Decimal

from sqlalchemy import (
    String, Integer, DateTime, ForeignKey,
    Numeric, Text
)
from sqlalchemy.orm import Mapped, mapped_column

from app.core.database import Base


class User(Base):
    __tablename__ = "users"

    id: Mapped[int] = mapped_column(
        Integer, primary_key=True
    )

    full_name: Mapped[str] = mapped_column(
        String(120), nullable=False
    )

    email: Mapped[str] = mapped_column(
        String(150), unique=True, nullable=False
    )

    password_hash: Mapped[str] = mapped_column(
        String(255), nullable=False
    )

    pin_hash: Mapped[str] = mapped_column(
        String(255), nullable=False
    )

    role: Mapped[str] = mapped_column(
        String(30), default="CLIENT"
    )


class Account(Base):
    __tablename__ = "accounts"

    id: Mapped[int] = mapped_column(
        Integer, primary_key=True
    )

    account_number: Mapped[str] = mapped_column(
        String(30), unique=True, nullable=False
    )

    user_id: Mapped[int] = mapped_column(
        ForeignKey("users.id"), nullable=False
    )

    balance: Mapped[Decimal] = mapped_column(
        Numeric(15, 2), default=Decimal("0.00")
    )

    currency: Mapped[str] = mapped_column(
        String(3), default="USD"
    )


class Transaction(Base):
    __tablename__ = "transactions"

    id: Mapped[int] = mapped_column(
        Integer, primary_key=True
    )

    sender_account_id: Mapped[int] = mapped_column(
        ForeignKey("accounts.id"), nullable=False
    )

    receiver_account_id: Mapped[int] = mapped_column(
        ForeignKey("accounts.id"), nullable=False
    )

    amount: Mapped[Decimal] = mapped_column(
        Numeric(15, 2), nullable=False
    )

    status: Mapped[str] = mapped_column(
        String(30), default="PENDING"
    )

    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        default=lambda: datetime.now(timezone.utc)
    )


class SecurityEvent(Base):
    __tablename__ = "security_events"

    id: Mapped[int] = mapped_column(
        Integer, primary_key=True
    )

    event_type: Mapped[str] = mapped_column(
        String(100), nullable=False
    )

    severity: Mapped[str] = mapped_column(
        String(30), default="LOW"
    )

    description: Mapped[str] = mapped_column(
        Text, nullable=False
    )

    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        default=lambda: datetime.now(timezone.utc)
    )
